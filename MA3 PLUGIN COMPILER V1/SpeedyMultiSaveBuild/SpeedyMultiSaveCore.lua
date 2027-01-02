-- SpeedyMultiSave - version 1.4
-- Copyright (c) iSpeedyG LLC. All rights reserved.
-- grandMA3 onPC for Windows/macOS and grandMA3 consoles. Compile for the target Lua runtime.

-- FIRST-USE DEFAULTS (later changes are made in the MA3 settings window)
local SAVE_TO_HARDDRIVE = 'YES'
local ENUMERATE_SHOWS = 'NO'
local DEFAULT_DELAY_SECONDS = 1
local ASK_FOR_DELAY = false
local SHOW_SAVE_SUMMARY = true

local SETTINGS_KEY = "iSpeedyGLLC_SpeedyMultiSave_Settings_v1"
local FIRST_USE_DEFAULTS = {
    internal = SAVE_TO_HARDDRIVE == 'YES',
    enumerate = ENUMERATE_SHOWS == 'YES',
    delay = DEFAULT_DELAY_SECONDS,
    ask = ASK_FOR_DELAY,
    summary = SHOW_SAVE_SUMMARY
}

local COPY_BUFFER_BYTES = 131072
local active = false
local temporary_counter = 0

local function notify(title, text)
    Printf('%s\n%s', title, text)
    MessageBox({title=title, message=text, commands={{name='OK',value=1}}})
end

local function path_under(parent, child)
    return parent:gsub('[/\\]+$','') .. '/' .. child
end

local function quote_shell(text)
    return "'" .. text:gsub("'", "'\\''") .. "'"
end

local function read_disk_plist(arguments)
    if type(io.popen) ~= 'function' then
        error('The Lua environment does not allow the macOS disk query.')
    end
    local stream, reason = io.popen('/usr/sbin/diskutil '..arguments..' 2>/dev/null', 'r')
    if not stream then error('Could not start the macOS disk query: '..tostring(reason)) end
    local data, read_error = stream:read('a')
    local closed = stream:close()
    if read_error or not closed or not data or not data:find('<plist',1,true) then
        error('macOS could not identify the connected disks. No destination paths were guessed.')
    end
    return data
end

local function decode_xml(text)
    local entities = {amp='&',lt='<',gt='>',quot='"',apos="'"}
    return (text:gsub('&([^;]+);',function(entity)
        if entities[entity] then return entities[entity] end
        local hex = entity:match('^#x(%x+)$')
        local dec = entity:match('^#(%d+)$')
        local number = hex and tonumber(hex,16) or dec and tonumber(dec)
        if number and number<=0x10FFFF and not (number>=0xD800 and number<=0xDFFF) then
            return utf8.char(number)
        end
        return '&'..entity..';'
    end))
end

local function plist_value(xml, key)
    local raw = xml:match('<key>'..key..'</key>%s*<string>(.-)</string>')
    if raw then return decode_xml(raw) end
    local flag = xml:match('<key>'..key..'</key>%s*<(%a+)%s*/>')
    if flag=='true' then return true end
    if flag=='false' then return false end
end

local function inspect_device(identifier)
    assert(identifier:match('^disk%d+[s%d]*$'), 'Unexpected macOS disk identifier')
    local xml = read_disk_plist('info -plist '..identifier)
    return {
        device=identifier,
        folder=plist_value(xml,'MountPoint'),
        uuid=plist_value(xml,'VolumeUUID'),
        label=plist_value(xml,'VolumeName'),
        protocol=plist_value(xml,'BusProtocol'),
        internal=plist_value(xml,'Internal'),
        writable=plist_value(xml,'WritableVolume')
    }
end

local function mac_targets()
    local devices, paths, targets = {}, {}, {}
    local inventory = read_disk_plist('list -plist external')
    for identifier in inventory:gmatch('<string>(disk%d+[s%d]*)</string>') do
        if not devices[identifier] then
            devices[identifier] = true
            local disk = inspect_device(identifier)
            if disk.protocol=='USB' and disk.internal~=true and disk.folder
                and disk.folder:sub(1,9)=='/Volumes/' and not paths[disk.folder] then
                disk.label = disk.label or disk.folder:match('([^/]+)$')
                paths[disk.folder] = true
                targets[#targets+1] = disk
            end
        end
    end
    table.sort(targets,function(left,right) return left.folder<right.folder end)
    return targets
end

local function read_property(object, key)
    local ok, value = pcall(function() return object[key] end)
    return ok and value or nil
end

local function host_platform()
    local system = tostring(HostOS()):lower()
    local device = tostring(HostType()):lower()
    if device=='console' and system=='linux' then return 'Console' end
    if device=='onpc' then
        if system=='mac' or system=='macos' then return 'Mac' end
        if system=='windows' then return 'Windows' end
    end
    error('Unsupported host: '..tostring(HostType())..' / '..tostring(HostOS()))
end

local function normal_path(path, platform)
    local result = path:gsub('\\','/'):gsub('/+$','')
    if platform=='Windows' then result=result:lower() end
    return result
end

local function is_removable(drive)
    local kind = tostring(read_property(drive,'drivetype') or read_property(drive,'DRIVETYPE') or ''):lower()
    return kind=='removable' or kind=='removeable'
end

local function native_targets(platform)
    local targets, paths = {}, {}
    for _, drive in ipairs(Root().Temp.DriveCollect) do
        if tonumber(drive.NO)~=1 and is_removable(drive) then
            local root = read_property(drive,'PATH') or read_property(drive,'path')
            assert(type(root)=='string' and root~='', 'A removable drive has no usable path')
            local key = normal_path(root,platform)
            assert(not paths[key], 'MA3 lists multiple removable drives at the same path: '..root
                ..'. Cannot identify separate destinations safely.')
            paths[key]=true
            targets[#targets+1] = {
                folder=root, label=tostring(read_property(drive,'Name') or root),
                number=tonumber(drive.NO), platform=platform
            }
        end
    end
    table.sort(targets,function(left,right) return normal_path(left.folder,platform)<normal_path(right.folder,platform) end)
    return targets
end

local function collect_targets(platform)
    if platform=='Mac' then return mac_targets() end
    return native_targets(platform)
end

local function prepare_destination(target, platform)
    if platform=='Mac' then
        local current = inspect_device(target.device)
        assert(current.folder==target.folder and current.uuid==target.uuid
            and current.protocol=='USB' and current.internal~=true,
            'The USB volume was disconnected, replaced or remounted')
        assert(current.writable~=false,'The USB volume is read-only')
        local folder = path_under(target.folder,'grandMA3/shared/shows')
        assert(os.execute('/bin/mkdir -p '..quote_shell(folder)),
            'The USB show directory could not be created or accessed')
        return folder
    end
    -- On Windows and consoles, let MA3 resolve/create its own removable show directory.
    local present = false
    for _, drive in ipairs(Root().Temp.DriveCollect) do
        local path = read_property(drive,'PATH') or read_property(drive,'path')
        if tonumber(drive.NO)==target.number and is_removable(drive) and type(path)=='string'
            and normal_path(path,platform)==normal_path(target.folder,platform) then
            present=true;break
        end
    end
    assert(present,'The removable drive changed or disconnected. Run the backup again.')
    local folder = GetPathOverrideFor('shows',target.folder,true)
    assert(type(folder)=='string' and folder~='', 'MA3 could not resolve the removable show directory')
    local root = normal_path(target.folder,platform)
    local resolved = normal_path(folder,platform)
    assert(resolved:sub(1,#root+1)==root..'/', 'MA3 resolved a directory outside the selected removable drive')
    return folder
end

local function show_catalog(folder)
    local files = DirList(folder,'*.show')
    assert(type(files)=='table','Could not read the internal show directory')
    local catalog = {}
    for _, file in pairs(files) do
        if type(file.name)=='string' then
            catalog[file.name] = {bytes=file.size, stamp=file.time}
        end
    end
    return catalog
end

local function save_source()
    local folder
    for _, drive in ipairs(Root().Temp.DriveCollect) do
        if tonumber(drive.NO)==1 then folder=drive.PATH; break end
    end
    assert(type(folder)=='string' and folder~='',
        'The internal show directory could not be identified')
    local old_files = show_catalog(folder)
    CmdIndirectWait('Drive 1')
    CmdIndirectWait(ENUMERATE_SHOWS=='YES' and 'SaveShow /Enumerate' or 'SaveShow')
    local title = Root().manetsocket.showfile
    assert(type(title)=='string' and title~='' and not title:find('[/\\]'),
        'The saved show filename could not be identified')
    local filename = title..'.show'
    local new_file = show_catalog(folder)[filename]
    assert(new_file and type(new_file.bytes)=='number' and new_file.bytes>0,
        'A nonempty saved show could not be confirmed')
    local old_file = old_files[filename]
    assert(not old_file or old_file.bytes~=new_file.bytes or old_file.stamp~=new_file.stamp,
        'The show file has an unchanged size and timestamp; retry after a second rather than copying a possibly stale save')
    return path_under(folder,filename), filename
end

local function verified_equal(source, candidate)
    local first = assert(io.open(source,'rb'))
    local second, problem = io.open(candidate,'rb')
    if not second then first:close(); error(problem) end
    local total = 0
    local ok, result = pcall(function()
        repeat
            local a, error_a = first:read(COPY_BUFFER_BYTES)
            local b, error_b = second:read(COPY_BUFFER_BYTES)
            assert(not error_a and not error_b, error_a or error_b)
            assert(a==b,'The copied file does not match the saved show')
            if not a then break end
            total = total+#a
        until false
        assert(total>0,'The saved show is empty')
        return total
    end)
    first:close(); second:close()
    if not ok then error(result) end
    return result
end

local function transfer(source, destination)
    temporary_counter = temporary_counter+1
    local staged = destination..'.usb-backup-'..os.time()..'-'..temporary_counter..'.tmp'
    local occupied = io.open(staged,'rb')
    if occupied then occupied:close(); error('A temporary backup file already exists') end
    local incoming = assert(io.open(source,'rb'))
    local outgoing, reason = io.open(staged,'wb')
    if not outgoing then incoming:close(); error(reason) end
    local ok, problem = pcall(function()
        repeat
            local block, read_error = incoming:read(COPY_BUFFER_BYTES)
            assert(not read_error,read_error)
            if not block then break end
            assert(outgoing:write(block))
        until false
        assert(outgoing:flush())
    end)
    local close_a, error_a = incoming:close()
    local close_b, error_b = outgoing:close()
    if not ok or not close_a or not close_b then
        os.remove(staged)
        error(problem or error_a or error_b)
    end
    local valid, bytes = pcall(verified_equal,source,staged)
    if not valid then os.remove(staged); error(bytes) end
    -- Windows cannot rename over an existing file. Preserve the previous backup
    -- under a unique sibling name until the replacement has been verified.
    local prior = destination..'.usb-backup-'..os.time()..'-'..temporary_counter..'.previous'
    local existing = io.open(destination,'rb')
    local parked = false
    if existing then
        existing:close()
        local collision = io.open(prior,'rb')
        if collision then collision:close(); os.remove(staged); error('A previous-backup staging name is occupied') end
        local moved, why = os.rename(destination,prior)
        if not moved then os.remove(staged); error('Could not preserve the previous backup: '..tostring(why)) end
        parked=true
    end
    local renamed, rename_error = os.rename(staged,destination)
    if not renamed then
        local restored = not parked or os.rename(prior,destination)
        os.remove(staged)
        error('Could not publish the new backup: '..tostring(rename_error)
            ..(restored and '' or '. Previous backup retained at '..prior))
    end
    local complete, final_bytes = pcall(verified_equal,source,destination)
    if not complete then
        -- Try to put the original name back. Never delete the valid previous copy.
        local set_aside = os.rename(destination,staged)
        local restored = set_aside and (not parked or os.rename(prior,destination))
        if restored then os.remove(staged) end
        error('Published copy failed verification: '..tostring(final_bytes)
            ..(parked and (restored and '. Previous backup restored.' or '. Previous backup retained at '..prior) or ''))
    end
    local cleanup_note
    if parked then
        local removed = os.remove(prior)
        if not removed then cleanup_note='Previous backup also retained at '..prior end
    end
    return final_bytes, cleanup_note
end

local function back_up_target(source, filename, target, platform)
    local folder = prepare_destination(target,platform)
    return transfer(source,path_under(folder,filename))
end

local function default_settings()
    return {
        internal = FIRST_USE_DEFAULTS.internal,
        enumerate = FIRST_USE_DEFAULTS.enumerate,
        delay = FIRST_USE_DEFAULTS.delay,
        ask = FIRST_USE_DEFAULTS.ask,
        summary = FIRST_USE_DEFAULTS.summary
    }
end

local function read_settings()
    local stored = GetVar(GlobalVars(), SETTINGS_KEY)
    if type(stored) == 'string' then
        local internal, enumerate, delay_text, ask, summary = stored:match('^v2|([01])|([01])|([%d%.]+)|([01])|([01])$')
        if not internal then
            -- Existing v1 settings keep their previous completion-popup behavior.
            internal, enumerate, delay_text, ask = stored:match('^v1|([01])|([01])|([%d%.]+)|([01])$')
            summary = '1'
        end
        local delay = tonumber(delay_text)
        if internal and delay and delay == delay and delay >= 0 and delay <= 60 then
            return {
                internal = internal == '1',
                enumerate = enumerate == '1',
                delay = delay,
                ask = ask == '1',
                summary = summary == '1'
            }, true
        end
    end
    return default_settings(), false
end

local function store_settings(settings)
    local encoded = table.concat({
        'v2',
        settings.internal and '1' or '0',
        settings.enumerate and '1' or '0',
        tostring(settings.delay),
        settings.ask and '1' or '0',
        settings.summary and '1' or '0'
    }, '|')
    assert(SetVar(GlobalVars(), SETTINGS_KEY, encoded), 'MA3 could not store the backup settings.')
end

local function edit_settings(settings, settings_only)
    local labels = {
        ask = "Ask each time    |    ",
        enumerate = "Enumerate show names    |    ",
        internal = "Save internally",
        summary = "Summary of saves"
    }
    while true do
        local choice = MessageBox({
            title = 'SpeedyMultiSave Settings',
            message = 'Choose the backup options for this show.',
            selectors = {
                {name = labels.internal, type = 1, selectedValue = settings.internal and 1 or 0, values = {No = 0, Yes = 1}},
                {name = labels.enumerate, type = 1, selectedValue = settings.enumerate and 1 or 0, values = {No = 0, Yes = 1}},
                {name = labels.ask, type = 1, selectedValue = settings.ask and 1 or 0, values = {No = 0, Yes = 1}},
                {name = labels.summary, type = 1, selectedValue = settings.summary and 1 or 0, values = {No = 0, Yes = 1}}
            },
            inputs = {{name = 'Delay seconds', value = tostring(settings.delay), whiteFilter = '0123456789.', vkPlugin = 'NumericInput'}},
            commands = {{name = settings_only and 'Save Settings' or 'Save and Back Up', value = 1}, {name = 'Cancel', value = 0}},
            autoCloseOnInput = false
        })
        if not choice or choice.result ~= 1 then
            return nil
        end
        local delay = tonumber(choice.inputs and choice.inputs['Delay seconds'])
        local values = choice.selectors
        local valid_choices = type(values) == 'table'
        if valid_choices then
            for _, key in ipairs({labels.internal, labels.enumerate, labels.ask, labels.summary}) do
                if values[key] ~= 0 and values[key] ~= 1 then
                    valid_choices = false
                end
            end
        end
        if delay and delay == delay and delay >= 0 and delay <= 60 and valid_choices then
            local updated = {
                internal = values[labels.internal] == 1,
                enumerate = values[labels.enumerate] == 1,
                ask = values[labels.ask] == 1,
                summary = values[labels.summary] == 1,
                delay = delay
            }
            store_settings(updated)
            return updated
        end
        notify('SpeedyMultiSave Settings', 'Select Yes or No for each option and enter a delay from 0 to 60 seconds.')
    end
end

local function first_setup_reminder()
    local answer = MessageBox({
        title = 'TO CHANGE SETTINGS',
        message = 'In Command Line type Plugin "SpeedyMultiSave" "Settings"',
        commands = {{name = 'OK', value = 1}}
    })
    return answer and answer.result == 1
end

return function(_display_handle, argument)
    if active then
        notify('SpeedyMultiSave', 'A backup is already running.')
        return
    end
    active = true
    local previous, saved_path
    local report, verified = {}, 0
    local summary_enabled = FIRST_USE_DEFAULTS.summary
    local target_count, internal_saved = 0, false
    local ok, problem = pcall(function()
        local command = tostring(argument or ''):match('^%s*(.-)%s*$'):lower()
        assert(command == '' or command == 'settings', 'Unknown argument. Use Settings to configure this plugin.')
        local settings_only = command == 'settings'
        local settings, configured = read_settings()
        summary_enabled = settings.summary
        if not configured or settings_only or settings.ask then
            local changed = edit_settings(settings, settings_only)
            if not changed then
                return
            end
            settings = changed
            summary_enabled = settings.summary
            -- The help popup is only the follow-up to the first successful setup.
            -- It appears BEFORE saving, never as part of the completion summary.
            if not configured and not first_setup_reminder() then
                return
            end
        end
        if settings_only then
            return
        end
        SAVE_TO_HARDDRIVE = settings.internal and 'YES' or 'NO'
        ENUMERATE_SHOWS = settings.enumerate and 'YES' or 'NO'
        local delay = settings.delay
        local platform = host_platform()
        local targets = collect_targets(platform)
        target_count = #targets
        Printf('SpeedyMultiSave detected host: %s', platform)
        assert(#targets > 0 or settings.internal, 'No mounted USB volumes were found. Nothing was saved or deleted.')
        previous = SelectedDrive()
        local filename
        saved_path, filename = save_source()
        internal_saved = true
        for index, target in ipairs(targets) do
            if index > 1 and delay > 0 then
                coroutine.yield(delay)
            end
            local copied, bytes, note = pcall(back_up_target, saved_path, filename, target, platform)
            if copied then
                verified = verified + 1
                report[#report + 1] = target.folder .. ': VERIFIED (' .. bytes .. ' bytes)'
                if note then
                    report[#report + 1] = note
                end
            else
                report[#report + 1] = target.folder .. ': FAILED - ' .. tostring(bytes)
            end
        end
        if #targets > 0 and verified == #targets and not settings.internal then
            local removed, why = os.remove(saved_path)
            internal_saved = not removed
            report[#report + 1] = removed and 'Internal save removed after all USB copies verified.'
                or 'Internal save retained: ' .. tostring(why)
        else
            report[#report + 1] = 'Internal save retained: ' .. saved_path
        end
        report[#report + 1] = ('USB copies verified: %d of %d'):format(verified, #targets)
        if verified ~= #targets then
            error('Some USB backups failed. The internal show has been retained.')
        end
    end)
    if previous and previous.NO then
        local restored, why = pcall(CmdIndirectWait, ('Drive %d'):format(previous.NO))
        if not restored then
            ok = false
            report[#report + 1] = 'Drive selection could not be restored: ' .. tostring(why)
        end
    end
    active = false
    if not ok then
        report[#report + 1] = tostring(problem)
        report[#report + 1] = 'Check the individual destination results above.'
    end
    if #report > 0 then
        local title = ok and 'SpeedyMultiSave complete' or 'SpeedyMultiSave needs attention'
        local text = table.concat(report, '\n')
        Printf('%s\n%s', title, text)
        local drive_count = verified + (internal_saved and 1 or 0)
        Printf('SpeedyMultiSave: saved to %d drive(s) (%d of %d USB copies verified; internal save %s).',
            drive_count, verified, target_count, internal_saved and 'retained' or 'not retained')
        if summary_enabled then
            MessageBox({title=title, message=text, commands={{name='OK',value=1}}})
        end
    end
end
