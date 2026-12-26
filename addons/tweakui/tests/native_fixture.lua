-- Injected between the read-only client excerpts in test.cjs.
local function load() return true end
local function remember() end
local function updateHandles() end
local function updateVisibility() end
local function profilePath() return "mock" end
local function MakeDirectory() return true end
local SETTINGS_FILE_ENSURE_ACCOUNT_DIR=MakeDirectory
local function SETTINGS_FILE_ATOMIC_SAVE(_,data)
    if HUD.fail then return false end
    HUD.persisted=copy(data)
    return true
end
local function apply(layout)
    local v=layout.map
    local f=ui.GetFrame("minimap")
    if v.x then f:SetOffset(math.floor(v.x*ui.GetSceneWidth()+0.5),math.floor(v.y*1080+0.5)) end
    f:Resize(math.floor(240*moduleScale(v)/100+0.5),240)
end
local function render()
    apply(activeLayout())
    refreshControls()
end
HUD.path="mock"
HUD.saved={version=7,active="hunt",sequence=0,
    profiles={hunt=copy(DEFAULT_LAYOUT),town=copy(DEFAULT_LAYOUT),boss=copy(DEFAULT_LAYOUT)}}
