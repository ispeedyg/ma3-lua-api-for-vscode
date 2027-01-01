--<version="0.4"/version>
--<build="2"/build>
-- SpeedyG: two consecutive Views for primary and instance-2 group banks.
-- Target: grandMA3 2.5.1.1 / Lua 5.5.0.
-- Run as a normal plugin or through RunLua Internal mode.

local CONFIG = {
    default_view = 80,
    screen = 1,
    open_when_done = true,
    include_front_house_rig = true,
}

-- Numbers and meanings stay fixed when fixtures are assigned later.
local ROLES = {
    {letter="A", name="Spot"},
    {letter="B", name="Wash"},
    {letter="C", name="Flood"},
    {letter="D", name="Strobe"},
    {letter="E", name="Tube"},
    {letter="F", name="Blinder"},
    {letter="G", name="Line"},
    {letter="H", name="Icon"},
}
local SLOTS = {
    "SymRig A", "SymRig B", "SymRig C", "SymRig D",
    "Pixel Master", "Special 1", "Special 2", "FX Block",
}

local VIEW_XML = [====[
<?xml version="1.0" encoding="UTF-8"?>
<GMA3 DataVersion="2.5.1.1">
    <View Name="SG Groups Large" ScreenContentMask="1" RequestedW="Default" RequestedH="Default">
        <ViewWidget Name="WindowGroupPool" Display="1" X="0" Y="0" W="2" H="20">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="0,0" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="2" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="1000,1000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="4" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="2000,2000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="6" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="3000,3000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="8" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="4000,4000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="10" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="5000,5000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="12" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="6000,6000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="14" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="7000,7000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="16" W="28" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="0" W="10" H="2" PresetPoolType="0" SnapToBlockSize="Yes">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="A000007C" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="99,99" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="12" Y="0" W="10" H="2" PresetPoolType="0" SnapToBlockSize="Yes">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="9000007C" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="199,199" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="2" Y="18" W="28" H="2" PresetPoolType="0" SnapToBlockSize="Yes">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="299,299" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="22" Y="0" W="8" H="2" PresetPoolType="0" SnapToBlockSize="Yes">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="4F4F4FFF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="597,598" />
        </ViewWidget>
        <ViewWidget Name="WindowViewPool" Display="1" X="32" Y="0" W="2" H="20" SnapToBlockSize="Yes">
            <PoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="2B2B31FF" EmptyColor="AAAAADA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="View" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="0,0" />
        </ViewWidget>
        <ViewWidget Name="WindowMacroPool" Display="1" X="30" Y="0" W="2" H="20" SnapToBlockSize="Yes">
            <MacroPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="800000FF" EmptyColor="AAAAADA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Macro" ExecutorStyle="No" Action="Call" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="920,923" />
        </ViewWidget>
    </View>
</GMA3>
]====]

local function lookup(address)
    local objects = ObjectList(address)
    return objects and objects[1] or nil
end

-- Runtime appended to the single, self-contained USB plugin.
local INSTANCE_SLOTS = {
    "Inst A2", "Inst B2", "Inst C2", "Inst D2",
    "Inst Master", "Special 3", "Special 4", "FX2 Block",
}
local PAGES = {
    {name="SG Groups Large", group_offset=0},
    {name="SG Groups Large Inst 2", group_offset=100},
}

local function group_specification()
    local result={}
    for role_index,role in ipairs(ROLES) do
        result[#result+1]={number=role_index,name="SG "..role.name}
        for page_index,page in ipairs(PAGES) do
            local slots=page_index==1 and SLOTS or INSTANCE_SLOTS
            for offset,slot in ipairs(slots) do
                result[#result+1]={
                    number=role_index*1000+page.group_offset+offset,
                    name="SG Group "..role.letter.." "..slot,
                }
            end
        end
    end
    if CONFIG.include_front_house_rig then
        for _,bank in ipairs({{base=100,name="Front"},{base=200,name="House"}}) do
            result[#result+1]={number=bank.base,name="SG "..bank.name}
            for zone=1,4 do
                result[#result+1]={number=bank.base+zone,name="SG "..bank.name.." Zone "..string.char(64+zone)}
            end
        end
        for index=1,3 do
            result[#result+1]={number=600+index,name="SG Rig Sym "..string.char(64+index)}
        end
    end
    return result
end

local function notify(message)
    Printf("%s",message)
    MessageBox({title="SpeedyG - Large Groups",message=message,commands={{name="OK",value=1}}})
end

local function choose_pair()
    local default=tostring(CONFIG.default_view)
    while true do
        local input=TextInput("SG Groups Large - first of two consecutive Views",default)
        if input==nil or input==false then return nil end
        local text=tostring(input):match("^%s*(.-)%s*$")
        local number=text:match("^%d+$") and tonumber(text) or nil
        if not number or number<1 or number>9998 then
            notify("Enter a starting View number from 1 to 9998. The second page uses the next View.")
        else
            default=tostring(number)
            local pages,status,occupied={},{},false
            for index,definition in ipairs(PAGES) do
                local page={number=number+index-1,name=definition.name,group_offset=definition.group_offset}
                page.existing=lookup("View "..page.number)
                pages[index]=page
                if page.existing then
                    occupied=true
                    status[#status+1]=string.format("View %d: '%s' (occupied)",page.number,tostring(page.existing.Name))
                else
                    status[#status+1]=string.format("View %d: available",page.number)
                end
            end
            if not occupied then return pages end
            local answer=MessageBox({
                title=string.format("View slots %d-%d",number,number+1),
                message=table.concat(status,"\n").."\n\nReplace the occupied Views and build both pages?\nEach occupied View will be backed up first.",
                commands={
                    {name="Choose another pair",value=2,order=1},
                    {name="Replace occupied Views",value=1,order=2},
                    {name="Cancel",value=0,order=3},
                },
            })
            if not answer or answer.success==false or answer.result==0 then return nil end
            if answer.result==1 then return pages end
        end
    end
end

local function page_xml(page)
    local xml=VIEW_XML:gsub('(<View Name=")[^"]*(")',function(before,after)
        return before..page.name..after
    end,1)
    local changed=0
    xml=xml:gsub('(<ViewWidget[^>]*>)(.-)(</ViewWidget>)',function(opening,body,closing)
        local x=tonumber(opening:match(' X="(%d+)"'))
        local y=tonumber(opening:match(' Y="(%d+)"'))
        if opening:find('Name="WindowGroupPool"',1,true) and x==2 and y and y>=2 and y<=16 and y%2==0 then
            local base=(y//2)*1000+page.group_offset
            local count
            body,count=body:gsub('ScrollV="[^"]*"','ScrollV="'..base..','..base..'"',1)
            if count~=1 then error("Missing row scroll settings in the embedded View template.",0) end
            changed=changed+1
        end
        return opening..body..closing
    end)
    if changed~=#ROLES then error("The embedded View does not contain all eight role rows.",0) end
    return xml
end

local function clear_widgets(view)
    while view:Count()>0 do
        local before=view:Count()
        if view:Delete(before)==false or view:Count()>=before then
            error("Could not clear the destination View's windows.",0)
        end
    end
end

return function()
    local created_groups={}
    local appearances,created_appearance
    local datapool,profile,groups,views,pages,view_path
    local separator=GetPathSeparator()

    local function check_context()
        if DataPool()~=datapool or CurrentProfile()~=profile then
            error("DataPool or profile changed during the build.",0)
        end
    end
    local function check_destination(page)
        check_context()
        if lookup("View "..page.number)~=page.existing then
            error("View "..page.number.." changed after the destination popup; stopped.",0)
        end
    end

    local function build()
        if CONFIG.screen~=1 then error("This template's windows are configured for screen 1.",0) end
        datapool,profile=DataPool(),CurrentProfile()
        groups=datapool and datapool.Groups
        views=profile and profile.Views
        if not groups or not views then error("Could not resolve the current Groups and UserProfile Views pools.",0) end

        appearances=ShowData().Appearances
        if not appearances then error("Could not resolve Appearances.",0) end

        pages=choose_pair()
        if not pages then return nil end
        -- Check BOTH chosen slots before any object creation or replacement.
        for _,page in ipairs(pages) do check_destination(page) end
        view_path=GetPath(Enums.PathType.UserViews,true)
        if not view_path or view_path=="" then error("Could not resolve the Views library folder.",0) end

        local wanted=group_specification()
        local missing,kept={},0
        for _,item in ipairs(wanted) do
            local existing=lookup("Group "..item.number)
            if existing then
                kept=kept+1
                Printf("KEEP Group %d: %s",item.number,tostring(existing.Name))
            else missing[#missing+1]=item end
        end

        -- Prepare both XML files and export every occupied View BEFORE either
        -- View is modified. A backup failure leaves both Views unchanged.
        for index,page in ipairs(pages) do
            check_destination(page)
            page.filename=string.format("SG_BuildLargeGroups_View%d_page%d_v03.xml",page.number,index)
            local file,open_error=io.open(view_path..separator..page.filename,"wb")
            if not file then error("Cannot write the generated View XML: "..tostring(open_error),0) end
            local write_ok,write_error=file:write(page_xml(page))
            local close_ok,close_error=file:close()
            if not write_ok or not close_ok then error("Cannot finish View XML: "..tostring(write_error or close_error),0) end
            if page.existing then
                local base=string.format("SG_GroupsLarge_before_View%d_%s",page.number,os.date("%Y%m%d_%H%M%S"))
                page.backup=base..".xml"
                local counter=1
                while FileExists(view_path..separator..page.backup) do
                    page.backup=base.."_"..counter..".xml";counter=counter+1
                end
                if not page.existing:Export(view_path,page.backup) or not FileExists(view_path..separator..page.backup) then
                    error("Could not back up View "..page.number..". Neither View was changed.",0)
                end
                Printf("BACKUP View %d: %s%s%s",page.number,view_path,separator,page.backup)
            end
        end

        for _,page in ipairs(pages) do
            check_destination(page)
            if page.existing then
                page.target=page.existing;page.updated=true
                clear_widgets(page.target)
            else
                page.target=views:Create(page.number,"View")
                if not page.target then error("Could not create View "..page.number,0) end
                page.created=true
            end
            if not page.target:Import(view_path,page.filename) then error("Could not import View "..page.number,0) end
            page.target.Name=page.name
            local resolved=lookup("View "..page.number)
            if not resolved or resolved.Name~=page.name then error("Could not verify View "..page.number,0) end
            Printf("VIEW %d: %s (%s)",page.number,page.name,page.created and "created" or "updated")
        end

        for _,item in ipairs(missing) do
            check_context()
            if lookup("Group "..item.number) then kept=kept+1
            else
				if item.number > groups:Count() then
					groups:Resize(item.number)
				end
				local group = groups:Create(item.number, "Group")
                if not group then error("Could not create Group "..item.number,0) end
                created_groups[#created_groups+1]=item.number
                group.Name=item.name
                local resolved=lookup("Group "..item.number)
                if not resolved or resolved.Name~=item.name then error("Could not verify Group "..item.number,0) end
                Printf("CREATE Group %d: %s (empty)",item.number,item.name)
            end
        end
        -- Embedded from SG Groups Large Appearance.xml; no external file required.
        check_context()
        local appearance=lookup('Appearance "GroupsLarge"')
        if not appearance then
            local number=900
            -- Reserve 901-908 for the A-H preset colors.
            while lookup("Appearance "..number) do
                number=number==900 and 909 or number+1
                if number>9999 then error("No free GroupsLarge appearance slot found.",0) end
            end
            appearance=appearances:Create(number,"Appearance")
            if not appearance then error("Could not create GroupsLarge appearance.",0) end
            created_appearance=number
            appearance.Name="GroupsLarge"
            appearance.Color="0.0000000000,0.0000000000,1.0000000000,1.0000000000"
        end
        for _,page in ipairs(pages) do
            page.target.Appearance=appearance
            if page.target.Appearance~=appearance then error("Could not assign GroupsLarge appearance to View "..page.number,0) end
        end
        return string.format("Views %d and %d built. %d empty groups created; %d existing groups preserved.",pages[1].number,pages[2].number,#created_groups,kept)
    end

    local ok,result=xpcall(build,debug.traceback)
    if not ok then
        local rollback_errors={}
        for index=#created_groups,1,-1 do
            local removed,value=pcall(function() return groups:Delete(created_groups[index]) end)
            if not removed or value==false then rollback_errors[#rollback_errors+1]="Group "..created_groups[index] end
        end
        for index=#(pages or {}),1,-1 do
            local page=pages[index]
            if page.created then
                local removed,value=pcall(function() return views:Delete(page.number) end)
                if not removed or value==false then rollback_errors[#rollback_errors+1]="View "..page.number end
            elseif page.updated then
                local restored,value=pcall(function()
                    clear_widgets(page.target)
                    return page.target:Import(view_path,page.backup)
                end)
                if not restored or value~=true then
                    rollback_errors[#rollback_errors+1]="View "..page.number.." (backup: "..view_path..separator..page.backup..")"
                end
            end
        end
        if created_appearance then
            local removed,value=pcall(function() return appearances:Delete(created_appearance) end)
            if not removed or value==false then rollback_errors[#rollback_errors+1]="Appearance "..created_appearance end
        end
        local message="Build stopped:\n"..tostring(result)
        if #rollback_errors>0 then message=message.."\nCheck unfinished objects: "..table.concat(rollback_errors,", ") end
        ErrPrintf("%s",message);notify(message);return
    end
    if result==nil then Printf("SG Groups Large cancelled; no show objects changed.");return end
    if CONFIG.open_when_done then
        local called,feedback=pcall(Cmd,string.format('View %d /Screen "%d"',pages[1].number,CONFIG.screen))
        if not called or feedback~="OK" then Printf("View recall needs checking: %s",tostring(feedback)) end
    end
    Printf("%s",result) -- History only: no completion popup.
end
