--<version="0.4"/version>
--<build="2"/build>
-- SpeedyG: eight preset Views, named empty presets, and navigation macros.
-- Target: grandMA3 2.5.1.1 / Lua 5.5.0. Run through RunLua Internal.
local CONFIG = {first_view=921,first_macro=921,working_view=103,screen=1}
local APPEARANCE_DATA = {
    {Name="Group A",Color="1.0000000000,0.3215686381,0.3215686381,1.0000000000",BackR="255",BackG="82",BackB="82",BackAlpha="255"},
    {Name="Group B",Color="1.0000000000,0.4745098054,0.2470588237,1.0000000000",BackR="255",BackG="121",BackB="63",BackAlpha="255"},
    {Name="Group C",Color="1.0000000000,0.6941176653,0.2588235438,1.0000000000",BackR="255",BackG="177",BackB="66",BackAlpha="255"},
    {Name="Group D",Color="1.0000000000,0.8549019694,0.4745098054,1.0000000000",BackR="255",BackG="218",BackB="121",BackAlpha="255"},
    {Name="Group E",Color="0.2509804070,0.2509804070,0.4784313738,1.0000000000",BackR="64",BackG="64",BackB="122",BackAlpha="255"},
    {Name="Group F",Color="0.4392156899,0.4352941215,0.8274509907,1.0000000000",BackR="112",BackG="111",BackB="211",BackAlpha="255"},
    {Name="Group G",Color="0.2039215714,0.6745098233,0.8784313798,1.0000000000",BackR="52",BackG="172",BackB="224",BackAlpha="255"},
    {Name="Group H",Color="0.2000000030,0.8509804010,0.6980392337,1.0000000000",BackR="51",BackG="217",BackB="178",BackAlpha="255"},
}
local PRESET_SLOTS = {
    {pool=1,offset=101,label="Dimmer On"},
    {pool=1,offset=102,label="Dimmer Off"},
    {pool=2,offset=1,label="Straight Down"},
    {pool=2,offset=2,label="Straight Up"},
    {pool=2,offset=3,label="Fan Out Down"},
    {pool=2,offset=4,label="Fan Out Up"},
    {pool=2,offset=5,label="Fan In Down"},
    {pool=2,offset=6,label="Ambient"},
    {pool=2,offset=7,label="Blind"},
    {pool=2,offset=9,label="Creative 1"},
    {pool=2,offset=10,label="Creative 2"},
    {pool=2,offset=11,label="Creative 3"},
    {pool=2,offset=13,label="Special 1"},
    {pool=2,offset=14,label="Special 2"},
    {pool=2,offset=17,label="Fan 2 Down"},
    {pool=2,offset=18,label="Fan 2 Up"},
    {pool=2,offset=19,label="Fan 3 Down"},
    {pool=2,offset=20,label="Fan 3 Up"},
    {pool=2,offset=21,label="Fan 4 Down"},
    {pool=2,offset=22,label="Fan 4 Up"},
    {pool=2,offset=23,label="Fan 5 Down"},
    {pool=2,offset=24,label="Fan 5 Up"},
    {pool=2,offset=25,label="Fan 6 Down"},
    {pool=2,offset=26,label="Fan 6 Up"},
    {pool=3,offset=1,label="Gobo Open"},
    {pool=3,offset=2,label="Gobo G1 1"},
    {pool=3,offset=3,label="Gobo G1 2"},
    {pool=3,offset=4,label="Gobo G1 3"},
    {pool=3,offset=5,label="Gobo G2 1"},
    {pool=3,offset=6,label="Gobo G2 2"},
    {pool=3,offset=7,label="Gobo G2 3"},
    {pool=3,offset=11,label="Gobo Rot Off"},
    {pool=3,offset=12,label="Gobo Rot Slow"},
    {pool=3,offset=13,label="Gobo Rot Fast"},
    {pool=5,offset=1,label="STRB Open"},
    {pool=5,offset=2,label="STRB Fast"},
    {pool=5,offset=3,label="STRB Slow"},
    {pool=5,offset=4,label="RSTRB Fast"},
    {pool=5,offset=5,label="RSTRB Slow"},
    {pool=5,offset=11,label="Prism Open"},
    {pool=5,offset=12,label="Prism 1"},
    {pool=5,offset=13,label="Prism 2"},
    {pool=5,offset=21,label="Iris Wide"},
    {pool=5,offset=22,label="Iris Mid"},
    {pool=5,offset=23,label="Iris Narrow"},
    {pool=5,offset=31,label="Frost Open"},
    {pool=5,offset=32,label="Frost Light"},
    {pool=5,offset=33,label="Frost Medium"},
    {pool=6,offset=1,label="Zoom Wide"},
    {pool=6,offset=2,label="Zoom Mid"},
    {pool=6,offset=3,label="Zoom Narrow"},
    {pool=6,offset=11,label="Focus Open Wide"},
    {pool=6,offset=12,label="Focus Open Mid"},
    {pool=6,offset=13,label="Focus Open Narrow"},
    {pool=6,offset=14,label="Focus G1 Wide"},
    {pool=6,offset=15,label="Focus G1 Mid"},
    {pool=6,offset=16,label="Focus G1 Narrow"},
    {pool=6,offset=17,label="Focus G2 Wide"},
    {pool=6,offset=18,label="Focus G2 Mid"},
    {pool=6,offset=19,label="Focus G2 Narrow"},
}

local VIEW_XML = [====[
<?xml version="1.0" encoding="UTF-8"?>
<GMA3 DataVersion="2.5.1.1">
    <View Name="Presets Group H" ScreenContentMask="1" RequestedW="Default" RequestedH="Default">
        <ViewWidget Name="WindowMacroPool" Display="1" X="30" Y="0" W="2" H="20">
            <MacroPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="800000FF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Macro" ExecutorStyle="No" Action="Call" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="920,920" />
        </ViewWidget>
        <ViewWidget Name="WindowViewPool" Display="1" X="6" Y="0" W="20" H="2">
            <PoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="2B2B31FF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="View" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="920,920" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="0" W="6" H="2" PresetPoolType="0">
            <PresetDimmerPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8100,8100" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="2" W="30" H="2" PresetPoolType="1">
            <PresetPositionPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="4" W="30" H="2" PresetPoolType="1">
            <PresetPositionPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8016,8016" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="6" W="22" H="2" PresetPoolType="2">
            <PresetGoboPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="22" Y="6" W="8" H="2" PresetPoolType="2">
            <PresetGoboPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8010,8010" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="8" W="12" H="2" PresetPoolType="4">
            <PresetBeamPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="12" Y="8" W="10" H="2" PresetPoolType="4">
            <PresetBeamPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8010,8010" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="22" Y="8" W="8" H="2" PresetPoolType="4">
            <PresetBeamPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8020,8020" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="10" W="8" H="2" PresetPoolType="4">
            <PresetBeamPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8030,8030" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="8" Y="10" W="22" H="2" PresetPoolType="5">
            <PresetFocusPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8010,8010" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="0" Y="12" W="8" H="2" PresetPoolType="5">
            <PresetFocusPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="8" Y="12" W="12" H="2" PresetPoolType="6">
            <PresetControlPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPresetPool" Display="1" X="20" Y="12" W="10" H="2" PresetPoolType="7">
            <PresetShapersPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="008080FF" EmptyColor="7A7A7DA0" ForNoneColor="67676EFF" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Preset" ExecutorStyle="No" DisplayMode="Text and Icon" Action="SelFix/At" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowSmartView" Display="1" X="0" Y="14" W="30" H="4">
            <SmartViewSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="33D9B2FF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" ShowBottomMenu="Yes" RightClickToEdit="Yes" PoolType="sMArt" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="0,0" />
        </ViewWidget>
        <ViewWidget Name="WindowGroupPool" Display="1" X="0" Y="18" W="30" H="2">
            <GroupPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="004080FF" EmptyColor="7A7A7DA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Group" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="8000,8000" />
        </ViewWidget>
        <ViewWidget Name="WindowPluginPool" Display="1" X="26" Y="0" W="4" H="2" SnapToBlockSize="Yes">
            <PluginPoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="700050FF" EmptyColor="AAAAADA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="Plugin" ExecutorStyle="No" Action="Call" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="15,15" />
        </ViewWidget>
        <ViewWidget Name="WindowViewPool" Display="1" X="32" Y="0" W="2" H="20" SnapToBlockSize="Yes">
            <PoolSettings FontSize="Default" RequestDefaultTitlebuttons="No" ShowEmpty="Yes" PoolColor="2B2B31FF" EmptyColor="AAAAADA0" ForNoneColor="FFFFFFA0" ForSomeColor="FFD700FF" ForAllColor="00FF00FF" RightClickToEdit="Yes" PoolType="View" ExecutorStyle="No" />
            <WindowAppearance WindowColor="00000000" />
            <WindowScrollPositions ScrollH="0,0" ScrollV="101,101" />
        </ViewWidget>
    </View>
</GMA3>
]====]

local function lookup(address)
    local list=ObjectList(address)
    return list and list[1] or nil
end

local function notify(message)
    Printf("%s",message)
    MessageBox({title="SpeedyG - Preset Views",message=message,commands={{name="OK",value=1}}})
end

local function view_xml(role)
    local name="SG Presets Group "..string.char(64+role)
    local xml=VIEW_XML:gsub('(<View Name=")[^"]*(")',function(before,after) return before..name..after end,1)
    local shifted=0
    xml=xml:gsub('(<ViewWidget[^>]*>)(.-)(</ViewWidget>)',function(opening,body,closing)
        if opening:find('Name="WindowPresetPool"',1,true) or opening:find('Name="WindowGroupPool"',1,true) then
            local count
            body,count=body:gsub('ScrollV="(%d+),(%d+)"',function(a,b)
                local left,right=tonumber(a),tonumber(b)
                if left<8000 or left>=9000 or right<8000 or right>=9000 then
                    error("Unexpected bank offset in the Group H template.",0)
                end
                return string.format('ScrollV="%d,%d"',left-8000+role*1000,right-8000+role*1000)
            end,1)
            if count~=1 then error("Missing scroll position in a preset/group window.",0) end
            shifted=shifted+1
        end
        return opening..body..closing
    end)
    if shifted~=14 then error("The template must contain 13 preset windows and one group window.",0) end
    return xml
end

local function clear_children(object)
    while object:Count()>0 do
        local before=object:Count()
        if object:Delete(before)==false or object:Count()>=before then error("Could not clear an existing object's children.",0) end
    end
end

return function()
    local datapool,profile,views,macros,preset_pools,appearances
    local entries,created_presets={},{}
    local separator=GetPathSeparator()
    local paths={}

    local function check_context()
        if DataPool()~=datapool or CurrentProfile()~=profile then error("DataPool or profile changed during the build.",0) end
    end
    local function check_entry(entry)
        check_context()
        if lookup(entry.kind.." "..entry.number)~=entry.existing then
            error(entry.kind.." "..entry.number.." changed after preflight.",0)
        end
    end
    local function backup(entry)
        if not entry.existing then return end
        local base=string.format("SG_Presets_before_%s%d_%s",entry.kind,entry.number,os.date("%Y%m%d_%H%M%S"))
        entry.backup=base..".xml"
        local suffix=1
        while FileExists(paths[entry.kind]..separator..entry.backup) do
            entry.backup=base.."_"..suffix..".xml";suffix=suffix+1
        end
        if not entry.existing:Export(paths[entry.kind],entry.backup)
            or not FileExists(paths[entry.kind]..separator..entry.backup) then
            error("Could not back up "..entry.kind.." "..entry.number..". No show objects were changed.",0)
        end
        Printf("BACKUP %s %d: %s%s%s",entry.kind,entry.number,paths[entry.kind],separator,entry.backup)
    end
    local function get_target(entry,pool)
        check_entry(entry)
        if entry.existing then
            entry.target=entry.existing;entry.updated=true
            clear_children(entry.target)
        else
            if entry.number>pool:Count() then pool:Resize(entry.number) end
            entry.target=pool:Create(entry.number,entry.kind)
            if not entry.target then error("Could not create "..entry.kind.." "..entry.number,0) end
            entry.created=true
        end
        return entry.target
    end

    local function build()
        datapool,profile=DataPool(),CurrentProfile()
        views=profile and profile.Views
        macros=datapool and datapool.Macros
        preset_pools=datapool and datapool.PresetPools
        appearances=ShowData().Appearances
        if not appearances then error("Could not resolve Appearances.",0) end
        if not views or not macros or not preset_pools then error("Could not resolve Views, Macros, and PresetPools.",0) end
        local appearance_entries={}
        for role=1,8 do
            local entry={kind="Appearance",number=900+role,role=role}
            entry.existing=lookup("Appearance "..entry.number)
            appearance_entries[#appearance_entries+1]=entry
        end
        local occupied={}
        for role=1,8 do
            local name="SG Presets Group "..string.char(64+role)
            local view={kind="View",number=CONFIG.first_view+role-1,name=name,role=role}
            local macro={kind="Macro",number=CONFIG.first_macro+role-1,name=name,role=role,view_number=view.number}
            for _,entry in ipairs({view,macro}) do
                entry.existing=lookup(entry.kind.." "..entry.number)
                entries[#entries+1]=entry
                if entry.existing then occupied[#occupied+1]=string.format("%s %d: %s",entry.kind,entry.number,tostring(entry.existing.Name)) end
            end
        end
        if #occupied>0 then
            local answer=MessageBox({
                title="Preset View/Macro slots are occupied",
                message=table.concat(occupied,"\n").."\n\nOverwrite these Views and Macros?\nExisting preset contents will be preserved. Backups are exported first.",
                commands={{name="Overwrite",value=1,order=1},{name="Cancel",value=0,order=2}},
            })
            if not answer or answer.success==false or answer.result~=1 then return nil end
        end
        for _,entry in ipairs(entries) do check_entry(entry) end

        local missing,kept={},0
        for role=1,8 do
            for _,slot in ipairs(PRESET_SLOTS) do
                local number=role*1000+slot.offset
                local address=slot.pool.."."..number
                local pool=preset_pools[slot.pool]
                if not pool then error("Preset pool "..slot.pool.." is unavailable.",0) end
                if lookup("Preset "..address) then
                    kept=kept+1
                else
                    missing[#missing+1]={pool=pool,number=number,address=address,name="SG Group "..string.char(64+role).." "..slot.label}
                end
            end
        end

        paths.View=GetPath(Enums.PathType.UserViews,true)
        paths.Macro=GetPath(Enums.PathType.UserMacros,true)
        if not paths.View or paths.View=="" or not paths.Macro or paths.Macro=="" then error("Could not resolve the View/Macro library paths.",0) end
        -- Prepare all generated files and all occupied-object backups first.
        for _,entry in ipairs(entries) do
            check_entry(entry)
            if entry.kind=="View" then
                entry.filename=string.format("SG_Presets_Group%s_View%d_v01.xml",string.char(64+entry.role),entry.number)
                local file,open_error=io.open(paths.View..separator..entry.filename,"wb")
                if not file then error("Cannot write generated View XML: "..tostring(open_error),0) end
                local written,write_error=file:write(view_xml(entry.role))
                local closed,close_error=file:close()
                if not written or not closed then error("Cannot finish View XML: "..tostring(write_error or close_error),0) end
            end
            backup(entry)
        end

        for _,entry in ipairs(entries) do
            if entry.kind=="View" then
                local target=get_target(entry,views)
                if not target:Import(paths.View,entry.filename) then error("Could not import View "..entry.number,0) end
                target.Name=entry.name
                local found=lookup("View "..entry.number)
                if not found or found.Name~=entry.name then error("Could not verify View "..entry.number,0) end
            end
        end
        -- Direct empty-object creation deliberately avoids storing programmer data.
        for _,item in ipairs(missing) do
            check_context()
            if lookup("Preset "..item.address) then kept=kept+1
            else
                -- Blank shows initially allocate fewer slots than our A-H banks.
                -- Grow the indexed pool before Create; never shrink or store programmer data.
                if item.number>item.pool:Count() then item.pool:Resize(item.number) end
                local preset=item.pool:Create(item.number)
                if not preset then error("Could not create Preset "..item.address,0) end
                created_presets[#created_presets+1]=item
                preset.Name=item.name
                local found=lookup("Preset "..item.address)
                if not found or found.Name~=item.name then error("Could not verify Preset "..item.address,0) end
                Printf("CREATE Preset %s: %s (empty)",item.address,item.name)
            end
        end
        for _,entry in ipairs(entries) do
            if entry.kind=="Macro" then
                local target=get_target(entry,macros)
                target.Name=entry.name
                local copy_line=target:Append()
                local call_line=target:Append()
                if not copy_line or not call_line then error("Could not create lines in Macro "..entry.number,0) end
                copy_line.Command=string.format("Copy View %d At View %d /Overwrite /NoConfirmation",entry.view_number,CONFIG.working_view)
                call_line.Command=string.format('View %d /Screen "%d"',entry.view_number,CONFIG.screen)
                if target:Count()~=2 then error("Unexpected line count in Macro "..entry.number,0) end
                Printf("MACRO %d: copy View %d to %d automatically, then recall %d",entry.number,entry.view_number,CONFIG.working_view,entry.view_number)
            end
        end
        -- Reuse occupied appearances; embed the supplied export's colors for blank shows.
        for _,entry in ipairs(appearance_entries) do
            check_entry(entry)
            local appearance=entry.existing
            if not appearance then
                entries[#entries+1]=entry
                appearance=get_target(entry,appearances)
                for property,value in pairs(APPEARANCE_DATA[entry.role]) do
                    appearance[property]=value
                end
            end
            local view=lookup("View "..(CONFIG.first_view+entry.role-1))
            view.Appearance=appearance
            if view.Appearance~=appearance then error("Could not assign Appearance "..entry.number,0) end
            local macro=lookup("Macro "..(CONFIG.first_macro+entry.role-1))
            macro.Appearance=appearance
            if macro.Appearance~=appearance then error("Could not assign Appearance "..entry.number.." to its navigation macro",0) end
        end
        return string.format("Preset Views %d-%d and Macros %d-%d built. %d empty presets created; %d existing presets preserved. View %d is overwritten only when a navigation macro runs.",CONFIG.first_view,CONFIG.first_view+7,CONFIG.first_macro,CONFIG.first_macro+7,#created_presets,kept,CONFIG.working_view)
    end

    local ok,result=xpcall(build,debug.traceback)
    if not ok then
        local cleanup_errors={}
        -- Restore macro references first, then remove new preset placeholders,
        -- and finally restore/remove Views created or replaced by this run.
        for _,kind in ipairs({"Macro","View","Appearance"}) do
            if kind=="View" then
                for index=#created_presets,1,-1 do
                    local item=created_presets[index]
                    local removed,value=pcall(function() return item.pool:Delete(item.number) end)
                    if not removed or value==false then cleanup_errors[#cleanup_errors+1]="Preset "..item.address end
                end
            end
            for index=#entries,1,-1 do
                local entry=entries[index]
                if entry.kind==kind then
                    if entry.created then
                        local pool=kind=="View" and views or (kind=="Macro" and macros or appearances)
                        local removed,value=pcall(function() return pool:Delete(entry.number) end)
                        if not removed or value==false then cleanup_errors[#cleanup_errors+1]=kind.." "..entry.number end
                    elseif entry.updated then
                        local restored,value=pcall(function()
                            clear_children(entry.target)
                            return entry.target:Import(paths[kind],entry.backup)
                        end)
                        if not restored or value~=true then cleanup_errors[#cleanup_errors+1]=kind.." "..entry.number.." (backup: "..paths[kind]..separator..entry.backup..")" end
                    end
                end
            end
        end
        local message="Preset builder stopped:\n"..tostring(result)
        if #cleanup_errors>0 then message=message.."\nCheck unfinished objects: "..table.concat(cleanup_errors,", ") end
        ErrPrintf("%s",message);notify(message);return
    end
    if result==nil then Printf("SG Preset Views cancelled; no show objects changed.");return end
    Printf("%s",result) -- No completion popup or automatic navigation-macro run.
end
