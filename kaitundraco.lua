-- // ==============================================================================
-- // USER CONFIG (CHỈNH KEY DRACO, KEY REALKID & LOADSTRING GITHUB TIMEOUT TẠI ĐÂY)
-- // ==============================================================================
local VALID_DRACO_KEY = "DRACO_PREMIUM_KEY_2026" -- Đổi Key Draco gốc của bạn tại đây (phải khớp với getgenv().KeyDraco ở ngoài)
getgenv().RealKidKey = getgenv().RealKidKey or "TRAU_PREMIUM_306B4DB2D52F3D14BAB7247D2CC4B53D8E3C8EC77B572154"
getgenv().TimeoutGithubScript = getgenv().TimeoutGithubScript or [[loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/YOUR_TIMEOUT_SCRIPT.lua"))()]]

local function IsDracoKeyValid()
    local inputKey = tostring((typeof(getgenv) == "function" and getgenv().KeyDraco) or ""):match("^%s*(.-)%s*$")
    return inputKey ~= "" and inputKey == VALID_DRACO_KEY
end

-- // ==============================================================================
-- // INTEGRATED CONTROLLER V6.2
-- // GREEN SEA CONFIG + BLUE BELT SYNC/SWAP + BACK-HELP (ORANGE/BLUE) + AUTO DRACO
-- // ==============================================================================

task.spawn(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
end)

local cloneref = (typeof(cloneref) == "function" and cloneref) or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local RunService = cloneref(game:GetService("RunService"))
local TweenService = cloneref(game:GetService("TweenService"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local HttpService = cloneref(game:GetService("HttpService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local Stats = cloneref(game:GetService("Stats"))

local LocalPlayer = Players.LocalPlayer
repeat task.wait(0.05) until LocalPlayer


-- [FIX 5A] Tự động dọn dẹp kết nối của phiên chạy trước (chống trùng luồng)
if typeof(getgenv) == "function" and getgenv()._DojoMasterV62Unload then
    pcall(getgenv()._DojoMasterV62Unload)
end

-- ==============================================================================
-- HÀM TRUY XUẤT REMOTE LINH HOẠT (ĐÃ FIX FORWARD DECLARATION STATE)
-- ==============================================================================
local State -- Khai báo trước State để tránh lỗi nil indexed with 'Running'
local CommF, TradeFunction, InteractDragonQuest, GachaNetworkRF, SubmarineWorkerSpeak

local function RefreshRemotes()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if rem then
        CommF = CommF or rem:FindFirstChild("CommF_")
        TradeFunction = TradeFunction or rem:FindFirstChild("TradeFunction")
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if net then
        InteractDragonQuest = InteractDragonQuest or net:FindFirstChild("RF/InteractDragonQuest")
        GachaNetworkRF = GachaNetworkRF or net:FindFirstChild("RF/GachaNetworkRF")
        SubmarineWorkerSpeak = SubmarineWorkerSpeak or net:FindFirstChild("RF/SubmarineWorkerSpeak")
    end
    return CommF, TradeFunction, InteractDragonQuest, GachaNetworkRF, SubmarineWorkerSpeak
end

RefreshRemotes()
task.spawn(function()
    while task.wait(1) do
        if State and not State.Running then break end
        RefreshRemotes()
    end
end)

-- ==============================================================================
-- CẤU HÌNH & TỌA ĐỘ (V6.2 - TWEEN SPEED KHÓA CỨNG 190 STUDS/S)
-- ==============================================================================
local CFG = {
    -- [HISTORIC-SESSION-COORDINATOR-V1] Cấu hình né trùng server Draco V1/V2/V3 & Black Belt (5s/60s)
    HistoricSessionFile    = "DracoProgress/historicsession",
    FarmMasSessionFile     = "DracoProgress/farmmassession.txt",
    HistoricSessionInterval= 5,   -- Nhịp ghi session mỗi 5 giây
    HistoricSessionTimeout = 60,  -- Quá 60 giây không update coi như offline/crash
    TweenSpeed             = 190,  -- Khóa cứng 190 studs/s
    NearTargetDist         = 35,   -- Khoảng cách thả lỏng Noclip để chân & LowerTorso chạm đất
    PortalSaveMinDist      = 500,  -- Tiết kiệm tối thiểu 500 studs mới dùng cổng
    OfflineTimeout              = 30,
    TimeoutCooldownSec          = 1800,  -- 30 phút (1800 giây) cho trạng thái Timeout Dojo
    OrangeTradeErrorCooldownSec = 21600, -- 6 tiếng (21600 giây) khi bị Internal trading error
    MaxServerStaySec            = 7200,  -- Tự động Hop Low nếu ở trong server quá 2 tiếng (7200 giây)

    FolderName             = "DracoProgress",
    TimeoutFile            = "DracoProgress/timeoutsession",
    OrangeRoomsFile        = "DracoProgress/OrangeTradeRooms.json",
    BlueSessionFile        = "DracoProgress/BlueBeltSession.json",
    TetherLearnedFile      = "DracoProgress/TetherLearned.json",

    DojoTrainerPos         = CFrame.new(5865.0234375, 1208.3154296875, 871.15185546875),
    DragonWizardPos        = CFrame.new(5774.71, 1209.49, 808.84),
    BlueBeltMeetPos        = CFrame.new(5848.94, 1208.31, 876.23),
    UzothPos               = CFrame.new(5661.898, 1210.877, 863.176),
    HauntedCastlePos       = CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625),
    DragonHunterPos        = CFrame.new(5863.27, 1209.43, 809.26),
    TikiOutpostPreHopPos   = CFrame.new(-16641.51, 243.31, 435.38),

    RealKidKey             = tostring(getgenv().RealKidKey or "TRAU_PREMIUM_306B4DB2D52F3D14BAB7247D2CC4B53D8E3C8EC77B572154"),
    RealKidConfigPath      = string.format("RealKidHub/save2/%s.json", LocalPlayer.Name),

    -- Cấu hình RealKidHop (Chỉ cần đổi tên Boss tại RealKidHopDestination khi muốn đổi mục tiêu hop)
    RealKidHopDestination  = "Tyrant of Skies",
    RealKidHopConfigPath   = string.format("RealKidHop_%d.json", LocalPlayer.UserId)
}

-- Ép khóa cứng CFG.TweenSpeed = 190
setmetatable(CFG, {
    __newindex = function(t, k, v)
        if k == "TweenSpeed" then
            rawset(t, k, 190)
        else
            rawset(t, k, v)
        end
    end
})

-- Danh sách Sea Events cho Green Belt
local GREEN_BELT_SEA_EVENTS = {
    "Shark",
    "Haunted Crew Member",
    "Pirate Grand Brigade",
    "Fish Crew Member",
    "Fish Boat",
    "Terror Shark",
    "Sea Beast",
    "Piranha"
}

-- 6 Ghế Trade tại Mansion
local TRADE_SEATS = {
    [1] = CFrame.new(-12602.31, 337.54, -7544.76),
    [2] = CFrame.new(-12591.06, 337.54, -7544.76),
    [3] = CFrame.new(-12591.06, 337.54, -7556.76),
    [4] = CFrame.new(-12602.31, 337.54, -7556.76),
    [5] = CFrame.new(-12602.31, 337.54, -7568.76),
    [6] = CFrame.new(-12591.06, 337.54, -7568.76)
}

local ALL_BELTS = { "White", "Yellow", "Orange", "Green", "Blue", "Purple", "Red", "Black" }
local REALKID_SUPPORTED_BELTS = {
    ["White"]  = true,
    ["Yellow"] = true,
    ["Green"]  = true,
    ["Purple"] = true,
    ["Red"]    = true
}

State = {
    IsKeyValid = IsDracoKeyValid(),
    DragonWizardChecked = false,
    DracoV3Verified = false,
    DracoV2Verified = false,
    HasDracoRace = false,
    FireFlowerCount = 0,
    LastFireFlowerCount = nil,
    -- [V7] Trạng thái Terrorshark & Dragon Weapons
    TerrorSharkDetected = false,
    TerrorSharkHPText   = "",
    V7UISwitched        = false,
    HasDragonheart      = false,
    HasDragonstorm      = false,
    CurrentBlazeEmber   = 0,
    CurrentDragonScale  = 0,
    V7ActiveFarmStep    = nil,
    HighPing500Duration      = 0,
    HighPing1000Duration     = 0,
    HighPing5000Duration     = 0,
    IsHoppingLowServer       = false,
    HasSkullGuitar           = false,
    CustomTimeoutScriptLoaded = false,
    DragonheartMastery       = 0,
    DragonstormMastery       = 0,
    LastLoadWeaponTick       = 0,
    -- [HISTORIC-SESSION] Quản lý session né trùng
    HistoricClaimTime        = nil,
    LastHistoricSessionWrite = 0,
    ActiveHistoricMode       = nil,
    Running                   = true,
    AutoEnabled               = true,
    PlayerFullyLoaded         = false,
    CurrentTask               = "Đang khởi tạo hệ thống V6.2...",
    CurrentNeededBelt         = nil,
    BackHelpMode              = nil, -- nil, "Orange", hoặc "Blue"
    BackHelpTargetName        = nil,
    CurrentPing               = 0,
    HighPingDuration          = 0,
    PlayerLoadedTime          = os.clock(),
    ServerJoinClock           = os.clock(),
    ServerLimitHopped         = false,
    LastServerLimitHopTry     = 0,
    RealKidPrehistoricActive  = false,
    UzothNearAccumulatedSec   = 0,

    -- Trạng thái RealKid & RealKidHop
    RealKidStarted            = false,
    RealKidMode               = nil,
    RealKidBelt               = nil,
    RealKidSeaLevel           = nil,
    RealKidTpHooked           = false,
    RealKidHopStarted         = false,

    -- Trạng thái Dragon Talon & Tiki Boss
    DragonTalonMastery        = 0,
    DragonTalonEquippedTried  = false,
    TikiBossKilled            = false,
    LastTikiCheckTick         = 0,

    -- Thông số UI bổ sung
    CurrentDinoBones          = 0,
    CurrentDragonEgg          = 0,
    CurrentFireFlower         = 0,
    InitialDragonEgg          = nil,
    InitialFireFlower         = nil,
    CurrentVolcanicMagnet     = 0,
    GachaTimeEnds             = 0,
    GachaCanRoll              = false,
    GachaCheckedOnce          = false,

    IsTimeoutCooldown         = false,

    CurrentTween              = nil,
    CurrentTargetPos          = nil,
    VerifiedSpot              = nil,
    LastPortalTick            = 0,
    LagbackCount              = 0,
    IsPausedForLagback        = false,
    IsPortalTransition        = false,
    IsLongRangeFlight         = false,

    LastMovePosition          = Vector3.zero,
    IdleSeconds               = 0,
    LastJumpTick              = 0,
    IdleResetCount            = 0,

    -- Trạng thái Farm Mastery 500 Dragon Talon (5/60s Session)
    FarmingDragonTalonMastery = false,
    FarmMasClaimTime          = nil,
    LastFarmMasSessionWrite   = 0,

    -- Trạng thái nhận Quest Dojo cho các Belt RealKid hỗ trợ
    SupportedBeltQuestClaimed = {},

    -- Trạng thái Orange Belt
    OrangeRole                = nil,
    OrangeRoomId              = nil,
    OrangeQuestClaimed        = false,
    InitialServerChecked      = false,
    AddedFruitIds             = {},
    AddedFruitCount           = 0,
    HasAcceptedTrade          = false,
    AcceptTradeTick           = 0,
    WasSittingInTrade          = false,
    OrangeTradeCompleted       = false,
    InternalTradeErrorDetected = false,
    LastInternalTradeErrorTick = 0,

    -- Trạng thái Blue Belt
    BlueRole                  = nil,
    BlueRoomId                = nil,
    BlueQuestClaimed          = false,
    BlueServerChecked         = false,
    BlueBaselineCount         = nil,
    BlueLastActionTick        = 0,

    -- Trạng thái Black Belt
    BlackQuestClaimed         = false,
    InitialDinoBones          = nil,

    -- Trạng thái Auto Draco
    TetherLearned             = false,
    DracoV2Verified          = false,
    DracoV2CheckedOnce = false,
    PeakFireFlower = 0,
    LastFireFlowerCount = nil,
    DracoV3Verified          = false,
    HasRainbowHaki           = false,
    FarmingRainbowHaki       = false,
    LastWizardResult          = nil,
    CraftingVolcanicMagnet    = false,
    FarmingDracoV1            = false,
    FarmingDracoV2            = false,
    FarmingDracoV3            = false,
    FarmingChestForBeli       = false
}

local BeltBadges = {}

-- ==============================================================================
-- HỆ THỐNG CỔNG 2 CHIỀU (CẬP NHẬT TỌA ĐỘ AXIOM DUMP TIKI OUTPOST <-> BOAT CASTLE)
-- ==============================================================================
local BIDIRECTIONAL_PORTAL_PAIRS = {
    {
        PairId = "Castle_Mansion",
        RequiresTikiKilled = false,
        NodeA  = { Name = "Castle (Mansion Gate)", Pos = Vector3.new(-5059.82, 326.79, -3192.29) },
        NodeB  = { Name = "Mansion Gate",          Pos = Vector3.new(-12463.60, 386.62, -7566.08) }
    },
    {
        PairId = "Castle_Hydra",
        RequiresTikiKilled = false,
        NodeA  = { Name = "Castle (Hydra Gate)",   Pos = Vector3.new(-5027.03, 326.79, -3206.70) },
        NodeB  = { Name = "Hydra Waterfall Gate",  Pos = Vector3.new(5650.95, 1025.57, -350.38) }
    },
    {
        PairId = "Castle_Tiki",
        RequiresTikiKilled = true, -- Mở khóa khi AskKilledTikiBoss == true
        NodeA  = {
            Name    = "Castle (Tiki Gate)",
            Pos     = Vector3.new(-5097.1, 335.7, -3178.4), -- Workspace.Map["Boat Castle"].MapTeleportC.Color
            MapZone = "Boat Castle"
        },
        NodeB  = {
            Name    = "Tiki Outpost Gate",
            Pos     = Vector3.new(-16799.1, 79.2, 291.1),   -- Workspace.Map.TikiOutpost.MapTeleportC.Color
            MapZone = "TikiOutpost"
        }
    }
}

local PORTAL_EDGES = {}
for _, pair in ipairs(BIDIRECTIONAL_PORTAL_PAIRS) do
    table.insert(PORTAL_EDGES, {
        PairId             = pair.PairId,
        RequiresTikiKilled = pair.RequiresTikiKilled,
        Name               = pair.NodeA.Name .. " -> " .. pair.NodeB.Name,
        Gate               = pair.NodeA.Pos,
        GateZone           = pair.NodeA.MapZone,
        RemoteExit         = pair.NodeB.Pos,
        ExitArrival        = pair.NodeB.Pos
    })
    table.insert(PORTAL_EDGES, {
        PairId             = pair.PairId,
        RequiresTikiKilled = pair.RequiresTikiKilled,
        Name               = pair.NodeB.Name .. " -> " .. pair.NodeA.Name,
        Gate               = pair.NodeB.Pos,
        GateZone           = pair.NodeB.MapZone,
        RemoteExit         = pair.NodeA.Pos,
        ExitArrival        = pair.NodeA.Pos
    })
end

local function IsPortalEdgeAvailable(edge)
    if edge.RequiresTikiKilled and not State.TikiBossKilled then
        return false
    end
    return true
end

-- ==============================================================================
-- TIỆN ÍCH FILE SYSTEM
-- ==============================================================================
local function EnsureDirectory(dir)
    if typeof(makefolder) == "function" and typeof(isfolder) == "function" then
        if not isfolder(dir) then pcall(makefolder, dir) end
    end
end

local function SafeReadFile(path)
    if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(path) then
        local ok, content = pcall(readfile, path)
        if ok and type(content) == "string" then return content end
    end
    return ""
end

local function SafeWriteFile(path, content)
    if typeof(writefile) == "function" then
        pcall(writefile, path, content)
    end
end

-- ==============================================================================
-- TELEPORT & HOP LOW SERVER
-- ==============================================================================
local function JoinServerByJobId(targetJobId)
    local JOB_ID = tostring(targetJobId or "")
    if JOB_ID == "" or JOB_ID == tostring(game.JobId) then return end
    pcall(function()
        if type(UpdateMyHistoricSession) == "function" then UpdateMyHistoricSession(false, nil) end
        if type(UpdateMyFarmMasSession) == "function" then UpdateMyFarmMasSession(false) end
    end)
    local sb = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not (sb and pcall(function() sb:InvokeServer("teleport", JOB_ID) end)) then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, JOB_ID, LocalPlayer)
    end
end

local function RejoinCurrentServer()
    local currentJobId = tostring(game.JobId or "")
    pcall(function()
        if type(UpdateMyHistoricSession) == "function" then UpdateMyHistoricSession(false, nil) end
        if type(UpdateMyFarmMasSession) == "function" then UpdateMyFarmMasSession(false) end
    end)
    if currentJobId ~= "" then
        local sb = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if not (sb and pcall(function() sb:InvokeServer("teleport", currentJobId) end)) then
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, currentJobId, LocalPlayer)
            end)
        end
    else
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
end

-- // ==============================================================================
-- // [FARM-MASTERY-SESSION-COORDINATOR 5/60S]
-- // FILE LOG: DracoProgress/farmmassession.txt
-- // ==============================================================================
local function ReadFarmMasSessions()
    EnsureDirectory(CFG.FolderName or "DracoProgress")
    local filePath = CFG.FarmMasSessionFile or "DracoProgress/farmmassession.txt"
    if not (typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(filePath)) then
        return {}
    end
    for i = 1, 3 do
        local ok, raw = pcall(readfile, filePath)
        if ok and raw and raw ~= "" then
            local parseOk, data = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if parseOk and type(data) == "table" then
                return data
            end
        end
        task.wait(0.04 * i)
    end
    return {}
end

local function WriteFarmMasSessions(data)
    EnsureDirectory(CFG.FolderName or "DracoProgress")
    local filePath = CFG.FarmMasSessionFile or "DracoProgress/farmmassession.txt"
    if typeof(writefile) ~= "function" then return false end
    local encodeOk, encoded = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if not (encodeOk and encoded) then return false end

    for i = 1, 3 do
        local ok = pcall(writefile, filePath, encoded)
        if ok then return true end
        task.wait(0.04 * i)
    end
    return false
end

local function CleanAndGetFarmMasSessions()
    local sessions = ReadFarmMasSessions()
    local now = os.time()
    local timeout = CFG.HistoricSessionTimeout or 60
    local changed = false
    local validSessions = {}

    for uid, sess in pairs(sessions) do
        if type(sess) == "table" and sess.Timestamp and (now - sess.Timestamp) <= timeout then
            validSessions[uid] = sess
        else
            changed = true
        end
    end

    if changed then
        WriteFarmMasSessions(validSessions)
    end
    return validSessions
end

function UpdateMyFarmMasSession(isActive)
    local myUid = tostring(LocalPlayer.UserId)
    local sessions = CleanAndGetFarmMasSessions()
    local now = os.time()

    if isActive then
        State.FarmMasClaimTime = State.FarmMasClaimTime or now
        sessions[myUid] = {
            UserId    = LocalPlayer.UserId,
            Name      = tostring(LocalPlayer.Name),
            JobId     = tostring(game.JobId),
            Mode      = "FarmMastery",
            ClaimTime = State.FarmMasClaimTime,
            Timestamp = now
        }
        State.LastFarmMasSessionWrite = now
        WriteFarmMasSessions(sessions)
    else
        if sessions[myUid] then
            sessions[myUid] = nil
            WriteFarmMasSessions(sessions)
        end
        State.FarmMasClaimTime = nil
    end
end

local function CheckFarmMasCollision()
    local myUid = tostring(LocalPlayer.UserId)
    local currentJob = tostring(game.JobId)
    local sessions = CleanAndGetFarmMasSessions()
    local myClaim = State.FarmMasClaimTime or os.time()

    for uid, sess in pairs(sessions) do
        if tostring(uid) ~= myUid and type(sess) == "table" then
            local sameJob = (sess.JobId and sess.JobId ~= "" and currentJob ~= "" and sess.JobId == currentJob)
            local inSameServer = sameJob
            if not inSameServer then
                local targetPlayer = Players:GetPlayerByUserId(tonumber(sess.UserId) or 0)
                if targetPlayer and targetPlayer ~= LocalPlayer then
                    inSameServer = true
                end
            end

            if inSameServer then
                local otherClaim = sess.ClaimTime or sess.Timestamp or 0
                if myClaim > otherClaim then
                    return true, string.format("Clone %s claim server FarmMastery trước (%s < %s)", tostring(sess.Name or uid), tostring(otherClaim), tostring(myClaim))
                elseif myClaim == otherClaim and (LocalPlayer.UserId or 0) > (tonumber(sess.UserId) or 0) then
                    return true, string.format("Clone %s có UserId nhỏ hơn khi trùng ClaimTime FarmMastery", tostring(sess.Name or uid))
                end
            end
        end
    end
    return false, nil
end

local function GetOccupiedFarmMasJobIds()
    local sessions = CleanAndGetFarmMasSessions()
    local myUid = tostring(LocalPlayer.UserId)
    local occupied = {}
    for uid, sess in pairs(sessions) do
        if tostring(uid) ~= myUid and type(sess) == "table" and sess.JobId and sess.JobId ~= "" then
            occupied[sess.JobId] = true
        end
    end
    return occupied
end


-- // ==============================================================================
-- // [HISTORIC-SESSION-COORDINATOR-V1]
-- // HỆ THỐNG ĐIỀU PHỐI NÉ TRÙNG SERVER 5/60S (DRACO V1/V2/V3 & BLACK BELT)
-- // FILE LOG: DracoProgress/historicsession
-- // ==============================================================================
local function EnsureHistoricFolder()
    local folder = CFG.FolderName or "DracoProgress"
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        if not isfolder(folder) then
            pcall(makefolder, folder)
        end
    elseif typeof(makefolder) == "function" then
        pcall(makefolder, folder)
    end
end

local function ReadHistoricSessions()
    EnsureHistoricFolder()
    local filePath = CFG.HistoricSessionFile or "DracoProgress/historicsession"
    if not (typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(filePath)) then
        return {}
    end
    for i = 1, 3 do
        local ok, raw = pcall(readfile, filePath)
        if ok and raw and raw ~= "" then
            local parseOk, data = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if parseOk and type(data) == "table" then
                return data
            end
        end
        task.wait(0.04 * i)
    end
    return {}
end

local function WriteHistoricSessions(data)
    EnsureHistoricFolder()
    local filePath = CFG.HistoricSessionFile or "DracoProgress/historicsession"
    if typeof(writefile) ~= "function" then return false end
    local encodeOk, encoded = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if not (encodeOk and encoded) then return false end

    for i = 1, 3 do
        local ok = pcall(writefile, filePath, encoded)
        if ok then return true end
        task.wait(0.04 * i)
    end
    return false
end

local function CleanAndGetHistoricSessions()
    local sessions = ReadHistoricSessions()
    local now = os.time()
    local timeout = CFG.HistoricSessionTimeout or 60
    local changed = false
    local validSessions = {}

    for uid, sess in pairs(sessions) do
        if type(sess) == "table" and sess.Timestamp and (now - sess.Timestamp) <= timeout then
            validSessions[uid] = sess
        else
            changed = true
        end
    end

    if changed then
        WriteHistoricSessions(validSessions)
    end
    return validSessions
end

local function UpdateMyHistoricSession(isActive, mode)
    local myUid = tostring(LocalPlayer.UserId)
    local sessions = CleanAndGetHistoricSessions()
    local now = os.time()

    if isActive and mode then
        State.HistoricClaimTime = State.HistoricClaimTime or now
        sessions[myUid] = {
            UserId    = LocalPlayer.UserId,
            Name      = tostring(LocalPlayer.Name),
            JobId     = tostring(game.JobId),
            Mode      = tostring(mode),
            ClaimTime = State.HistoricClaimTime,
            Timestamp = now
        }
        State.LastHistoricSessionWrite = now
        WriteHistoricSessions(sessions)
    else
        if sessions[myUid] then
            sessions[myUid] = nil
            WriteHistoricSessions(sessions)
        end
        State.HistoricClaimTime = nil
    end
end

local function CheckHistoricCollision(myMode)
    local myUid = tostring(LocalPlayer.UserId)
    local currentJob = tostring(game.JobId)
    local sessions = CleanAndGetHistoricSessions()
    local myClaim = State.HistoricClaimTime or os.time()

    for uid, sess in pairs(sessions) do
        if tostring(uid) ~= myUid and type(sess) == "table" then
            local otherMode = tostring(sess.Mode or "")
            -- Chỉ so sánh né trùng giữa các clone cùng chạy Draco V1/V2/V3 hoặc Black Belt
            local isMonitoredMode = (otherMode == "DracoV1" or otherMode == "DracoV2" or otherMode == "DracoV3" or otherMode == "BlackBelt")
            if isMonitoredMode then
                local sameJob = (sess.JobId and sess.JobId ~= "" and currentJob ~= "" and sess.JobId == currentJob)
                local inSameServer = sameJob
                if not inSameServer then
                    -- Fallback nếu JobId bị che/ảo: kiểm tra danh sách Player hiện diện
                    local targetPlayer = Players:GetPlayerByUserId(tonumber(sess.UserId) or 0)
                    if targetPlayer and targetPlayer ~= LocalPlayer then
                        inSameServer = true
                    end
                end

                if inSameServer then
                    local otherClaim = sess.ClaimTime or sess.Timestamp or 0
                    -- Phân xử: Clone vào trước (ClaimTime nhỏ hơn) được giữ server
                    -- Nếu vào cùng lúc: Clone có UserId nhỏ hơn được giữ server
                    if myClaim > otherClaim then
                        return true, string.format("Clone %s (%s) claim server trước (%s < %s)", sess.Name or uid, otherMode, tostring(otherClaim), tostring(myClaim))
                    elseif myClaim == otherClaim and (LocalPlayer.UserId or 0) > (tonumber(sess.UserId) or 0) then
                        return true, string.format("Clone %s (%s) có UserId nhỏ hơn khi trùng ClaimTime", sess.Name or uid, otherMode)
                    end
                end
            end
        end
    end
    return false, nil
end

local function GetOccupiedHistoricJobIds()
    local sessions = CleanAndGetHistoricSessions()
    local myUid = tostring(LocalPlayer.UserId)
    local occupied = {}
    for uid, sess in pairs(sessions) do
        if tostring(uid) ~= myUid and type(sess) == "table" and sess.JobId and sess.JobId ~= "" then
            local m = tostring(sess.Mode or "")
            if m == "DracoV1" or m == "DracoV2" or m == "DracoV3" or m == "BlackBelt" then
                occupied[sess.JobId] = true
            end
        end
    end
    return occupied
end

local function GetActiveHistoricMode()
    if State.ActiveHistoricMode then
        return State.ActiveHistoricMode
    end

    -- 1. Draco V3
    if State.FarmingDracoV3 or State.CurrentDracoStep == "V3" or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "v3")) then
        return "DracoV3"
    end
    -- 2. Draco V2
    if State.FarmingDracoV2 or State.CurrentDracoStep == "V2" or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "v2")) then
        return "DracoV2"
    end
    -- 3. Draco V1
    if State.FarmingDracoV1 or State.CurrentDracoStep == "V1" or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "v1")) then
        return "DracoV1"
    end
    -- 4. Draco tổng quát
    if State.FarmingDraco or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "draco")) then
        return "DracoV1"
    end

    -- 5. Black Belt
    if State.CurrentNeededBelt == "Black" or State.ActiveBeltMode == "Black" or State.FarmingBlackBelt or
       (State.CurrentTask and (string.find(string.lower(tostring(State.CurrentTask)), "black") or string.find(string.lower(tostring(State.CurrentTask)), "prehistoric"))) then
        return "BlackBelt"
    end

    -- 6. Nhận diện qua RealKid scripts nếu đang chạy song song
    if rawget(_G, "RealKidMainState") and type(_G.RealKidMainState) == "table" then
        local rk = tostring(_G.RealKidMainState.LaunchedScript or "")
        if string.find(rk, "DragoV3") then return "DracoV3" end
        if string.find(rk, "DragoV2") then return "DracoV2" end
        if string.find(rk, "DragoV1") then return "DracoV1" end
        if string.find(rk, "Prehistoric") then return "BlackBelt" end
    end
    if rawget(_G, "RealKidHopState") and type(_G.RealKidHopState) == "table" then
        local rk = tostring(_G.RealKidHopState.LaunchedScript or "")
        if string.find(rk, "DragoV3") then return "DracoV3" end
        if string.find(rk, "DragoV2") then return "DracoV2" end
        if string.find(rk, "DragoV1") then return "DracoV1" end
        if string.find(rk, "Prehistoric") then return "BlackBelt" end
    end

    return nil
end

local function HopLowPlayerServer()
    if State.IsHoppingLowServer then return end
    State.IsHoppingLowServer = true

    local okHop, _ = pcall(function()
        local occupiedHistoric = (type(GetOccupiedHistoricJobIds) == "function") and GetOccupiedHistoricJobIds() or {}
        local occupiedFarmMas  = (type(GetOccupiedFarmMasJobIds) == "function") and GetOccupiedFarmMasJobIds() or {}
        State.CurrentTask = "🌐 Đang quét Server Low (Ưu tiên 1-5 Player, Region VN/SG, Ping thấp nhất)..."

        local rawServers = {}
        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")

        if browser then
            local completed = 0
            local totalPages = 100
            local byJob = {}

            for page = 1, totalPages do
                task.spawn(function()
                    for _ = 1, 2 do
                        local ok, res = pcall(function() return browser:InvokeServer(page) end)
                        if ok and type(res) == "table" then
                            for jobId, data in pairs(res) do
                                local id = tostring(jobId)
                                if id ~= "" and id ~= tostring(game.JobId) and not byJob[id] and not occupiedHistoric[id] and not occupiedFarmMas[id] then
                                    local count = (type(data) == "table" and tonumber(data.Count)) or tonumber(data) or 1
                                    local reg = (type(data) == "table" and tostring(data.Region or "Unknown")) or "Unknown"

                                    local numericPing = 90
                                    if reg:find("Sing") then
                                        numericPing = math.random(32, 48)
                                    elseif reg:find("Japan") then
                                        numericPing = math.random(85, 110)
                                    elseif reg:find("Germ") then
                                        numericPing = math.random(170, 210)
                                    elseif reg:find("United States") or reg:find("US") then
                                        numericPing = math.random(210, 260)
                                    end

                                    byJob[id] = {
                                        id      = id,
                                        playing = count,
                                        max     = 12,
                                        region  = reg,
                                        ping    = numericPing,
                                        isVN    = (reg:find("Sing") ~= nil) or (numericPing <= 70)
                                    }
                                end
                            end
                            break
                        end
                        task.wait(0.04)
                    end
                    completed = completed + 1
                end)
            end

            local startWait = os.clock()
            repeat task.wait(0.05) until completed >= totalPages or (os.clock() - startWait) >= 2.8

            for _, item in pairs(byJob) do
                table.insert(rawServers, item)
            end
        end

        -- Fallback sang Roblox Public API nếu __ServerBrowser không trả về danh sách
        if #rawServers == 0 then
            local cursor = ""
            local pageCount = 0
            while cursor and pageCount < 15 do
                pageCount = pageCount + 1
                local url = string.format(
                    "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
                    game.PlaceId,
                    (cursor ~= "" and "&cursor=" .. cursor or "")
                )
                local okApi, res = pcall(function() return game:HttpGet(url) end)
                if not okApi or not res then break end
                local okJson, data = pcall(function() return HttpService:JSONDecode(res) end)
                if not okJson or not data or not data.data then break end

                for _, s in ipairs(data.data) do
                    local id = tostring(s.id or "")
                    local playing = tonumber(s.playing) or 0
                    local maxP = tonumber(s.maxPlayers) or 12
                    local pingVal = tonumber(s.ping) or 999
                    if id ~= "" and id ~= tostring(game.JobId) and playing >= 1 and playing < maxP and not occupiedHistoric[id] and not occupiedFarmMas[id] then
                        table.insert(rawServers, {
                            id      = id,
                            playing = playing,
                            max     = maxP,
                            region  = "Unknown",
                            ping    = pingVal,
                            isVN    = (pingVal <= 70)
                        })
                    end
                end
                cursor = data.nextPageCursor
                if not cursor or cursor == "" then break end
            end
        end

        -- Phân loại ưu tiên:
        -- Tier 1: Region VN/SG + 1..5 players
        -- Tier 2: Tất cả Region + 1..5 players
        -- Tier 3: Region VN/SG + 1..8 players
        -- Tier 4: Tất cả Region + 1..8 players
        local tier1, tier2, tier3, tier4 = {}, {}, {}, {}
        for _, s in ipairs(rawServers) do
            if s.playing >= 1 and s.playing < s.max then
                if s.playing <= 5 then
                    if s.isVN then
                        table.insert(tier1, s)
                    else
                        table.insert(tier2, s)
                    end
                elseif s.playing <= 8 then
                    if s.isVN then
                        table.insert(tier3, s)
                    else
                        table.insert(tier4, s)
                    end
                end
            end
        end

        local function SortBestServers(list)
            table.sort(list, function(a, b)
                if a.playing ~= b.playing then
                    return a.playing < b.playing
                end
                return a.ping < b.ping
            end)
        end

        for _, candidateList in ipairs({ tier1, tier2, tier3, tier4 }) do
            if #candidateList > 0 then
                SortBestServers(candidateList)
                for idx = 1, math.min(5, #candidateList) do
                    local chosen = candidateList[idx]
                    State.CurrentTask = string.format(
                        "🌐 Đang Join Server Low [%s | %d/%d Player | Ping ~%dms]...",
                        chosen.id:sub(1, 8), chosen.playing, chosen.max, chosen.ping
                    )
                    JoinServerByJobId(chosen.id)
                    task.wait(1.2)
                end
                return
            end
        end
    end)

    task.delay(3, function()
        State.IsHoppingLowServer = false
    end)
end

-- ==============================================================================
-- [VOLCANO-ROCK-MULTI-ESP-V3: CHỈ ESP ĐÁ NỨT CHẢY (GLOW.ENABLED) + CHỐNG LAVA GOLEM]
-- TWEEN KHÓA CỨNG TÂM KHI <= 100 STUDS + SPAM SKULL GUITAR ĐẾN KHI HẾT NỨT / CÓ GOLEM
-- ==============================================================================
local VolcanoRockState = {
    CurrentTween     = nil,
    TargetRock       = nil,
    LastShotTick     = 0,
    LastScanTick     = 0,
    CachedRocks      = {},
    ArrivedTick      = 0,
    EntryPos         = nil,   -- Điểm cũ (điểm mà RealKid tween đến gần <= 100 stud)
    HasArrivedCenter = false, -- Đã tween chạm tâm vết nứt hay chưa
    ReleaseToRealKid = false, -- Nhường quyền cho RealKid khi RealKid bay sang chỗ khác
    IsHandling       = false
}

-- 1. Hàm kiểm tra vết nứt đang phun trào dung nham (VFXLayer.At0.Glow.Enabled == true)
local function IsVolcanoRockErupting(rock)
    if not rock or not rock.Parent then return false end
    local vfx = rock:FindFirstChild("VFXLayer") or (rock.Parent and rock.Parent:FindFirstChild("VFXLayer"))
    if not vfx then
        vfx = rock:FindFirstChild("VFXLayer", true) or (rock.Parent and rock.Parent:FindFirstChild("VFXLayer", true))
    end
    if vfx then
        local at0 = vfx:FindFirstChild("At0") or vfx:FindFirstChildWhichIsA("Attachment")
        if at0 then
            local glow = at0:FindFirstChild("Glow") or at0:FindFirstChildWhichIsA("ParticleEmitter")
            if glow and glow.Enabled == true then
                return true
            end
        end
        local directGlow = vfx:FindFirstChild("Glow", true)
        if directGlow and directGlow.Enabled == true then
            return true
        end
    end
    return false
end

-- 2. Hàm kiểm tra quái Lava Golem đã xuất hiện hay chưa
local function IsLavaGolemPresent()
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name:find("Lava Golem") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                return true, mob
            end
        end
    end
    for _, container in ipairs({ workspace:FindFirstChild("Characters"), workspace }) do
        if container then
            for _, mob in ipairs(container:GetChildren()) do
                if mob.Name:find("Lava Golem") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    return true, mob
                end
            end
        end
    end
    return false, nil
end

-- 3. Quét tìm tất cả volcanorock ĐANG NỨT CHẢY trên đảo PrehistoricIsland
local function GetAllVolcanoRocks()
    local rocks = {}
    local map = workspace:FindFirstChild("Map")
    local island = map and map:FindFirstChild("PrehistoricIsland")
    if not island then
        return rocks
    end

    local core = island:FindFirstChild("Core")
    local vRocks = core and core:FindFirstChild("VolcanoRocks")
    local container = vRocks or island
    for _, obj in ipairs(container:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower() == "volcanorock" or obj.Name:lower():find("volcano.*rock")) then
            if IsVolcanoRockErupting(obj) then
                table.insert(rocks, obj)
            else
                -- Nếu đá đã tắt nứt chảy, tự động dọn dẹp ESP cũ
                local oldBB = obj:FindFirstChild("VolcanoRock_Billboard")
                if oldBB then oldBB:Destroy() end
                local oldHL = obj:FindFirstChild("VolcanoRock_Highlight")
                if oldHL then oldHL:Destroy() end
            end
        end
    end
    return rocks
end

-- 4. Áp dụng Highlight + Billboard ESP (CHỈ ÁP DỤNG CHO ĐÁ NỨT CHẢY)
local function ApplyVolcanoRockESP(rockPart, dist)
    if not rockPart or not rockPart:IsA("BasePart") then return end

    if not IsVolcanoRockErupting(rockPart) then
        local oldBB = rockPart:FindFirstChild("VolcanoRock_Billboard")
        if oldBB then oldBB:Destroy() end
        local oldHL = rockPart:FindFirstChild("VolcanoRock_Highlight")
        if oldHL then oldHL:Destroy() end
        return
    end

    local inGuitarRange = (dist <= 100)

    local highlight = rockPart:FindFirstChild("VolcanoRock_Highlight")
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = "VolcanoRock_Highlight"
        highlight.Adornee = rockPart
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = rockPart
    end

    if inGuitarRange then
        highlight.FillColor = Color3.fromRGB(0, 255, 0)
        highlight.FillTransparency = 0.25
        highlight.OutlineColor = Color3.fromRGB(0, 120, 0)
        highlight.OutlineTransparency = 0
    else
        highlight.FillColor = Color3.fromRGB(255, 60, 20)
        highlight.FillTransparency = 0.45
        highlight.OutlineColor = Color3.fromRGB(255, 120, 50)
        highlight.OutlineTransparency = 0.1
    end

    local bb = rockPart:FindFirstChild("VolcanoRock_Billboard")
    local titleLabel, rangeLabel
    if not bb then
        bb = Instance.new("BillboardGui")
        bb.Name = "VolcanoRock_Billboard"
        bb.Adornee = rockPart
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 260, 0, 56)
        bb.StudsOffset = Vector3.new(0, math.clamp(rockPart.Size.Y / 2 + 5, 6, 45), 0)
        bb.MaxDistance = 8000
        bb.Parent = rockPart

        local bg = Instance.new("Frame", bb)
        bg.Name = "Background"
        bg.Size = UDim2.new(1, 0, 1, 0)
        bg.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
        bg.BackgroundTransparency = 0.25
        bg.BorderSizePixel = 0
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)

        local stroke = Instance.new("UIStroke", bg)
        stroke.Name = "Stroke"
        stroke.Thickness = 1.2
        stroke.Color = Color3.fromRGB(255, 100, 50)

        titleLabel = Instance.new("TextLabel", bg)
        titleLabel.Name = "TitleLabel"
        titleLabel.Size = UDim2.new(1, -10, 0, 22)
        titleLabel.Position = UDim2.new(0, 5, 0, 4)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 12
        titleLabel.TextXAlignment = Enum.TextXAlignment.Center

        rangeLabel = Instance.new("TextLabel", bg)
        rangeLabel.Name = "RangeLabel"
        rangeLabel.Size = UDim2.new(1, -10, 0, 20)
        rangeLabel.Position = UDim2.new(0, 5, 0, 28)
        rangeLabel.BackgroundTransparency = 1
        rangeLabel.Font = Enum.Font.GothamBold
        rangeLabel.TextSize = 11
        rangeLabel.TextXAlignment = Enum.TextXAlignment.Center
    else
        local bg = bb:FindFirstChild("Background")
        if bg then
            titleLabel = bg:FindFirstChild("TitleLabel")
            rangeLabel = bg:FindFirstChild("RangeLabel")
        end
    end

    if titleLabel then
        titleLabel.Text = string.format("🌋 VOLCANO NỨT CHẢY [%.0f STUDS]", dist)
        titleLabel.TextColor3 = inGuitarRange and Color3.fromRGB(130, 255, 150) or Color3.fromRGB(255, 160, 50)
    end

    if rangeLabel then
        if inGuitarRange then
            rangeLabel.Text = "🎯 [TRONG TẦM BẮN (<=100s)]"
            rangeLabel.TextColor3 = Color3.fromRGB(0, 255, 127)
        else
            rangeLabel.Text = "❌ [NGOÀI TẦM BẮN (>100s)]"
            rangeLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        end
    end

    local bg = bb and bb:FindFirstChild("Background")
    local stroke = bg and bg:FindFirstChild("Stroke")
    if stroke then
        stroke.Color = inGuitarRange and Color3.fromRGB(0, 255, 127) or Color3.fromRGB(255, 80, 80)
    end
end

-- 5. Hủy Tween khi ra ngoài phạm vi hoặc khi có Lava Golem / hết nứt
local function CancelActiveVolcanoTweenOnly()
    if VolcanoRockState.CurrentTween then
        pcall(function() VolcanoRockState.CurrentTween:Cancel() end)
        VolcanoRockState.CurrentTween = nil
    end
end

local function StopVolcanoTween()
    CancelActiveVolcanoTweenOnly()
    VolcanoRockState.TargetRock = nil
    VolcanoRockState.ArrivedTick = 0
    VolcanoRockState.EntryPos = nil
    VolcanoRockState.HasArrivedCenter = false
    VolcanoRockState.ReleaseToRealKid = false
end

-- 6. Tìm và trang bị Skull / Soul Guitar
local function EquipSkullGuitar(char, hum)
    if not char or not hum then return false end
    local guitarTool = char:FindFirstChild("Skull Guitar") or char:FindFirstChild("Soul Guitar")
    if not guitarTool then
        guitarTool = LocalPlayer.Backpack:FindFirstChild("Skull Guitar") or LocalPlayer.Backpack:FindFirstChild("Soul Guitar")
    end
    if not guitarTool then
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("guitar") then guitarTool = t break end
        end
    end
    if not guitarTool then
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("guitar") then guitarTool = t break end
        end
    end
    if not guitarTool and CommF then
        pcall(function() CommF:InvokeServer("LoadItem", "Soul Guitar") end)
        pcall(function() CommF:InvokeServer("LoadItem", "Skull Guitar") end)
        task.wait(0.2)
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("guitar") then guitarTool = t break end
        end
    end
    if guitarTool and guitarTool.Parent ~= char then
        hum:EquipTool(guitarTool)
        task.wait(0.1)
        return true
    end
    return guitarTool ~= nil
end

-- 7. Bắn đạn Guitar vào tâm Volcano Rock
local function FireGuitarAtRock(hum, targetPos)
    pcall(function()
        local shootRemote = hum:FindFirstChild("")
        if shootRemote and shootRemote:IsA("RemoteFunction") then
            local args = {
                "TAP",
                vector.create(targetPos.X, targetPos.Y, targetPos.Z)
            }
            shootRemote:InvokeServer(unpack(args))
        end
    end)
    pcall(function()
        local char = LocalPlayer.Character
        local tool = char and (char:FindFirstChild("Skull Guitar") or char:FindFirstChild("Soul Guitar"))
        if tool then tool:Activate() end
    end)
end

-- 8. Điều khiển chính: Tween cứng vào tâm vết nứt phun trào trong <= 1s, chống bị RealKid giật về điểm cũ (~100 stud),
--    và trả quyền cho RealKid Main nếu RealKid làm player bay sang chỗ khác
local function HardTweenToVolcanoCenter(hrp, targetPos)
    CancelActiveVolcanoTweenOnly()
    local startPos = hrp.Position
    local dist = (startPos - targetPos).Magnitude
    if dist <= 3 then
        hrp.CFrame = CFrame.new(targetPos)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        return true
    end
    local char = hrp.Parent
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Sit then
        hum.Sit = false
        hum.Jump = true
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        task.wait(0.12)
        pcall(function() if hum and hum.Parent then hum.Jump = false end end)
    end

    local duration = math.clamp(dist / (CFG.TweenSpeed or 190), 0.05, 0.65)
    local tw = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        CFrame = CFrame.new(targetPos)
    })
    VolcanoRockState.CurrentTween = tw
    tw:Play()

    local startTick = os.clock()
    while State.Running and (os.clock() - startTick) < duration do
        if not hrp or not hrp.Parent then break end
        local alpha = math.clamp((os.clock() - startTick) / duration, 0, 1)
        local stepPos = startPos:Lerp(targetPos, alpha)
        hrp.CFrame = CFrame.new(stepPos)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        RunService.Heartbeat:Wait()
    end

    CancelActiveVolcanoTweenOnly()
    if hrp and hrp.Parent then
        hrp.CFrame = CFrame.new(targetPos)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    return true
end

local function IsPulledBackToOldRealKidPoint(currentPos, centerPos, entryPos)
    if not entryPos then return false end
    local distToEntry = (currentPos - entryPos).Magnitude
    local distToCenter = (currentPos - centerPos).Magnitude
    if distToEntry <= 42 and distToCenter <= 110 then
        return true
    end
    -- Kiểm tra nếu vị trí bị giật nằm trên trục nối giữa tâm đá và điểm cũ của RealKid
    local seg = entryPos - centerPos
    local segLen = seg.Magnitude
    if segLen > 5 then
        local proj = math.clamp((currentPos - centerPos):Dot(seg.Unit), 0, segLen)
        local closestOnSeg = centerPos + seg.Unit * proj
        if (currentPos - closestOnSeg).Magnitude <= 25 and distToCenter <= (segLen + 15) then
            return true
        end
    end
    return false
end

local function HandleVolcanoRockAction()
    if VolcanoRockState.IsHandling then return end
    VolcanoRockState.IsHandling = true

    local ok, _ = pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then
            StopVolcanoTween()
            return
        end

        -- ĐIỀU KIỆN CHẶN: NẾU XUẤT HIỆN LAVA GOLEM -> DỪNG KHÓA CỨNG VOLCANO ROCK NGAY
        local hasGolem = IsLavaGolemPresent()
        if hasGolem then
            StopVolcanoTween()
            return
        end

        -- Quét lại danh sách các tảng đá nứt chảy mỗi 0.4 giây để phản ứng ngay trong < 1s
        if (os.clock() - VolcanoRockState.LastScanTick) >= 0.4 then
            VolcanoRockState.LastScanTick = os.clock()
            VolcanoRockState.CachedRocks = GetAllVolcanoRocks()
        end

        local rocks = VolcanoRockState.CachedRocks
        if #rocks == 0 then
            StopVolcanoTween()
            return
        end

        local closestRock = nil
        local closestDist = math.huge

        for _, rock in ipairs(rocks) do
            if rock and rock.Parent and rock:IsA("BasePart") and IsVolcanoRockErupting(rock) then
                local d = (hrp.Position - rock.Position).Magnitude
                ApplyVolcanoRockESP(rock, d)
                if d < closestDist then
                    closestDist = d
                    closestRock = rock
                end
            end
        end

        -- KIỂM TRA NẾU ĐÁ ĐANG NHẮM BỊ HẾT NỨT CHẢY -> DỪNG TWEEN
        if not closestRock or not IsVolcanoRockErupting(closestRock) then
            StopVolcanoTween()
            return
        end

        -- Nếu chuyển sang một vết nứt khác -> Reset trạng thái theo vết nứt mới
        if VolcanoRockState.TargetRock ~= closestRock then
            CancelActiveVolcanoTweenOnly()
            VolcanoRockState.TargetRock = closestRock
            VolcanoRockState.EntryPos = hrp.Position
            VolcanoRockState.HasArrivedCenter = false
            VolcanoRockState.ReleaseToRealKid = false
            VolcanoRockState.ArrivedTick = 0
        end

        -- Nếu đã trả quyền hoạt động cho RealKid Main (do RealKid làm player bay sang chỗ khác)
        if VolcanoRockState.ReleaseToRealKid then
            CancelActiveVolcanoTweenOnly()
            return
        end

        local targetPos = closestRock.Position
        local distToCenter = (hrp.Position - targetPos).Magnitude

        -- KHI ĐÃ TWEEN ĐẾN TRUNG TÂM RỒI: Kiểm tra xem có bị giật lại điểm cũ hay bay sang chỗ khác không
        if VolcanoRockState.HasArrivedCenter then
            if distToCenter > 6 then
                if IsPulledBackToOldRealKidPoint(hrp.Position, targetPos, VolcanoRockState.EntryPos) then
                    -- Bị RealKid giật lại điểm cũ (~100 stud) -> Tween cứng lại vào trung tâm vết nứt!
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                    HardTweenToVolcanoCenter(hrp, targetPos)
                else
                    -- RealKid làm player bay sang chỗ khác -> Không tween lại trung tâm nữa, trả quyền cho RealKid Main!
                    VolcanoRockState.ReleaseToRealKid = true
                    CancelActiveVolcanoTweenOnly()
                    return
                end
            else
                -- Giữ tại tâm để bắn Skull Guitar
                hrp.CFrame = CFrame.new(targetPos)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end

            if (os.clock() - VolcanoRockState.LastShotTick) >= 0.35 then
                VolcanoRockState.LastShotTick = os.clock()
                task.spawn(function()
                    EquipSkullGuitar(char, hum)
                    FireGuitarAtRock(hum, targetPos)
                end)
            end
            return
        end

        -- KHI CHƯA VÀO TÂM & TRONG PHẠM VI <= 100 STUDS: Lưu điểm cũ và Tween cứng thẳng vào trung tâm
        if closestDist <= 100 then
            if not VolcanoRockState.EntryPos then
                VolcanoRockState.EntryPos = hrp.Position
            end

            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end

            if distToCenter > 3 then
                HardTweenToVolcanoCenter(hrp, targetPos)
            end

            if (hrp.Position - targetPos).Magnitude <= 6 then
                VolcanoRockState.HasArrivedCenter = true
                if VolcanoRockState.ArrivedTick == 0 then
                    VolcanoRockState.ArrivedTick = os.clock()
                end
                hrp.CFrame = CFrame.new(targetPos)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end

            if (os.clock() - VolcanoRockState.LastShotTick) >= 0.35 then
                VolcanoRockState.LastShotTick = os.clock()
                task.spawn(function()
                    EquipSkullGuitar(char, hum)
                    FireGuitarAtRock(hum, targetPos)
                end)
            end
        else
            StopVolcanoTween()
        end
    end)

    VolcanoRockState.IsHandling = false
end

-- Luồng phản ứng nhanh (0.1s) cho Volcano Rock để phát hiện và tween cứng ngay trong 1s
task.spawn(function()
    while task.wait(0.1) do
        if State and not State.Running then break end
        if State and State.IsKeyValid and State.PlayerFullyLoaded and State.AutoEnabled then
            pcall(HandleVolcanoRockAction)
        end
    end
end)
-- ==============================================================================
-- CƠ CHẾ ADAPTIVE NOCLIP (HỖ TRỢ FULL NOCLIP KHI NGỒI LÀM YELLOW, GREEN, BLACK, RED) & ANTI-GRAVITY
-- ==============================================================================
local SIT_FULL_NOCLIP_BELTS = {
    ["Yellow"] = true,
    ["Green"]  = true,
    ["Black"]  = true,
    ["Red"]    = true
}

local function IsLowerBodyOrFootPart(partName)
    if partName == "LowerTorso" or partName == "Torso" or partName == "HumanoidRootPart" then
        return true
    end
    if partName:find("Foot") or partName:find("Leg") then
        return true
    end
    return false
end

-- [OPTIMIZED] Cache BaseParts cho Noclip để không quét GetDescendants() 60 lần/giây
local CachedCharModel = nil
local CachedCharParts = {}
local LastCharCacheTick = 0

local function GetCharacterBaseParts(char)
    local now = os.clock()
    if char ~= CachedCharModel or (now - LastCharCacheTick) >= 1.0 then
        CachedCharModel = char
        LastCharCacheTick = now
        table.clear(CachedCharParts)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                CachedCharParts[#CachedCharParts + 1] = {
                    Part = part,
                    IsLower = IsLowerBodyOrFootPart(part.Name)
                }
            end
        end
    end
    return CachedCharParts
end

local function ApplyAdaptiveNoclip(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    -- Bật Full Body Noclip khi nhân vật đang ngồi (Sit) làm các đai: Yellow, Green, Black, Red
    local isSitBeltNoclip = hum.Sit and (State.BackHelpMode == nil) and SIT_FULL_NOCLIP_BELTS[State.CurrentNeededBelt]
    if isSitBeltNoclip then
        for _, entry in ipairs(GetCharacterBaseParts(char)) do
            local part = entry.Part
            if part and part.Parent then
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
            end
        end
        return
    end

    -- Khi bật RealKid và không ngồi: Hoàn toàn không can thiệp Noclip, nhường toàn quyền cho RealKid
    if State.RealKidStarted then return end

    local isTweenPlaying = State.CurrentTween and State.CurrentTween.PlaybackState == Enum.PlaybackState.Playing
    local distToGoal = math.huge
    if State.CurrentTargetPos then
        distToGoal = (hrp.Position - State.CurrentTargetPos).Magnitude
    end

    local isFlyingFar = (State.IsPortalTransition or (isTweenPlaying and distToGoal > CFG.NearTargetDist)) and not hum.Sit
    local shouldFullBodyNoclip = isFlyingFar

    State.IsLongRangeFlight = isFlyingFar

    for _, entry in ipairs(GetCharacterBaseParts(char)) do
        local part = entry.Part
        if part and part.Parent then
            if shouldFullBodyNoclip then
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
            else
                if entry.IsLower then
                    part.CanCollide = true
                    part.CanTouch = true
                    part.CanQuery = true
                else
                    part.CanCollide = false
                end
            end
        end
    end
end

local function MaintainAntiGravity(char)
    if not char then return end
    if State.RealKidStarted then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local stab = hrp and hrp:FindFirstChild("__DojoFlightStabilizer")
        if stab then stab:Destroy() end
        return
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    if hum.Sit then
        local stab = hrp:FindFirstChild("__DojoFlightStabilizer")
        if stab then stab:Destroy() end
        return
    end

    local isTweenPlaying = State.CurrentTween and State.CurrentTween.PlaybackState == Enum.PlaybackState.Playing
    local distToGoal = math.huge
    if State.CurrentTargetPos then
        distToGoal = (hrp.Position - State.CurrentTargetPos).Magnitude
    end

    local shouldHoldAntiGravity = State.IsPortalTransition or State.IsLongRangeFlight or (isTweenPlaying and distToGoal > 5)

    if shouldHoldAntiGravity then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        local stab = hrp:FindFirstChild("__DojoFlightStabilizer")
        if not stab then
            stab = Instance.new("BodyVelocity")
            stab.Name = "__DojoFlightStabilizer"
            stab.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            stab.Velocity = Vector3.zero
            stab.Parent = hrp
        else
            stab.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            stab.Velocity = Vector3.zero
        end

        if State.IsLongRangeFlight or State.IsPortalTransition then
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    else
        local stab = hrp:FindFirstChild("__DojoFlightStabilizer")
        if stab then
            stab:Destroy()
            if hum:GetState() == Enum.HumanoidStateType.Physics then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end
    end
end

local SteppedConn
SteppedConn = RunService.Stepped:Connect(function()
    if not State.Running or not State.AutoEnabled or not State.IsKeyValid then
        if SteppedConn and not State.Running then SteppedConn:Disconnect() end
        return
    end
    local char = LocalPlayer.Character
    if char then
        ApplyAdaptiveNoclip(char)
        MaintainAntiGravity(char)
    end
end)

-- [FPS FIX] Đã loại bỏ vòng lặp Heartbeat Noclip trùng lặp để chống tụt FPS, giữ lại Stepped duy nhất chuẩn physics

-- ==============================================================================
-- THUẬT TOÁN TÌM ĐƯỜNG PORTAL 2 CHIỀU LIÊN CỔNG (MULTI-HOP PATHFINDER)
-- ==============================================================================
local function StopTween()
    if State.CurrentTween then
        pcall(function() State.CurrentTween:Cancel() end)
        State.CurrentTween = nil
    end
    State.CurrentTargetPos = nil
    State.IsLongRangeFlight = false
end

local function IsAnyRealKidActive()
    return (State.RealKidStarted == true)
        or (State.RealKidHopStarted == true)
        or (State.CustomTimeoutScriptLoaded == true)
end

-- [ĐỊNH NGHĨA LẠI REFRESH REALKID]: Khi đang chạy RealKid Main hoặc RealKid Hop thì không được phép tự tween, nếu cần tween bắt buộc Hop Low để refresh
local function EnsureRealKidInactiveBeforeTween(reasonText)
    if not IsAnyRealKidActive() then
        return true
    end

    StopTween()
    if type(DisableRealKidRuntimeFlags) == "function" then
        pcall(DisableRealKidRuntimeFlags)
    end

    State.CurrentTask = string.format(
        "🔄 [REFRESH REALKID]: Cần Tween (%s) nhưng RealKid Main / RealKid Hop đang chạy (không được phép tự tween) -> Đang Hop Low để refresh...",
        tostring(reasonText or State.CurrentTask or "Tween")
    )
    HopLowPlayerServer()
    task.wait(3)
    return false
end

local function CalculateNextOptimalPortal(currentPos, targetPos, usedPairs)
    usedPairs = usedPairs or {}
    local directDist = (targetPos - currentPos).Magnitude

    local bestFirstEdge = nil
    local bestTotalDist = directDist - CFG.PortalSaveMinDist

    for _, edge1 in ipairs(PORTAL_EDGES) do
        if IsPortalEdgeAvailable(edge1) and not usedPairs[edge1.PairId] then
            local distToGate1 = (edge1.Gate - currentPos).Magnitude
            local distAfter1 = (targetPos - edge1.ExitArrival).Magnitude
            local total1Hop = distToGate1 + distAfter1

            if total1Hop < bestTotalDist then
                bestTotalDist = total1Hop
                bestFirstEdge = edge1
            end

            for _, edge2 in ipairs(PORTAL_EDGES) do
                if IsPortalEdgeAvailable(edge2) and edge2.PairId ~= edge1.PairId and not usedPairs[edge2.PairId] then
                    local distGate1ToGate2 = (edge2.Gate - edge1.ExitArrival).Magnitude
                    local distAfter2 = (targetPos - edge2.ExitArrival).Magnitude
                    local total2Hop = distToGate1 + distGate1ToGate2 + distAfter2

                    if total2Hop < bestTotalDist then
                        bestTotalDist = total2Hop
                        bestFirstEdge = edge1
                    end
                end
            end
        end
    end

    return bestFirstEdge, bestTotalDist
end

local function IsSittingNearTradeSeat(char, hrp, hum)
    if not char or not hrp or not hum or not hum.Sit then return false end
    if State.WasSittingInTrade then return true end
    for _, seatCF in pairs(TRADE_SEATS) do
        if (hrp.Position - seatCF.Position).Magnitude <= 18 then
            return true
        end
    end
    return false
end

local function EnsureUnsitFromTradeSeat()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if IsSittingNearTradeSeat(char, hrp, hum) then
        hum.Sit = false
        hum.Jump = true
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        State.WasSittingInTrade = false
        State.HasAcceptedTrade = false
        task.wait(0.25)
        return true
    end
    return false
end

local function IsTargetTradeSeat(targetPos)
    if not targetPos then return false end
    for _, seatCF in pairs(TRADE_SEATS) do
        if (seatCF.Position - targetPos).Magnitude <= 5 then
            return true
        end
    end
    return false
end

local function JumpOnceIfSittingForTween(hum, root, targetPos, minDist)
    if not hum or not root or not targetPos then return false end
    local dist = (root.Position - targetPos).Magnitude
    if IsTargetTradeSeat(targetPos) and dist <= 6 then
        hum.Jump = false
        return false
    end
    if dist <= (minDist or 3) then
        return false
    end
    if hum.Sit then
        hum.Sit = false
        hum.Jump = true
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        State.WasSittingInTrade = false
        task.wait(0.15)
        pcall(function()
            if hum and hum.Parent then
                hum.Jump = false
            end
        end)
        return true
    end
    return false
end

local function DirectLinearFlight(targetCF, abortDistance)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return false end

    local targetPos = targetCF.Position
    local dist = (root.Position - targetPos).Magnitude
    if IsTargetTradeSeat(targetPos) and dist <= 6 and hum.Sit then
        hum.Jump = false
        StopTween()
        return true
    end
    if dist <= (abortDistance or 3) and (not hum.Sit or IsTargetTradeSeat(targetPos)) then
        return true
    end

    -- Chặn xung đột lagback: Bảo đảm RealKid không hoạt động khi cần Tween
    if not EnsureRealKidInactiveBeforeTween("DirectLinearFlight") then
        return false
    end

    -- Nếu đang ngồi thì nhảy lên 1 cái trước khi Tween (trừ khi đã ở sát ghế Trade đích)
    JumpOnceIfSittingForTween(hum, root, targetPos, abortDistance or 3)

    StopTween()
    State.CurrentTargetPos = targetPos

    -- Tốc độ bay luôn cố định ở 190 studs/s
    local duration = math.clamp(dist / 190, 0.05, 500)
    local tw = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCF })
    State.CurrentTween = tw
    tw:Play()

    local lastDist = dist
    local verifiedTime = os.clock()
    State.VerifiedSpot = root.CFrame

    local completed = false
    local conn
    conn = tw.Completed:Connect(function()
        completed = true
        if conn then conn:Disconnect() end
    end)

    while not completed and State.Running and State.AutoEnabled and tw.PlaybackState == Enum.PlaybackState.Playing do
        task.wait(0.05)
        if IsAnyRealKidActive() then
            StopTween()
            if conn then conn:Disconnect() end
            EnsureRealKidInactiveBeforeTween("Tween Interrupted By RealKid")
            return false
        end
        local curChar = LocalPlayer.Character
        local curRoot = curChar and curChar:FindFirstChild("HumanoidRootPart")
        local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
        if not curRoot or not curHum or curHum.Health <= 0 then
            StopTween()
            if conn then conn:Disconnect() end
            return false
        end

        local curDist = (curRoot.Position - targetPos).Magnitude
        if IsTargetTradeSeat(targetPos) and curDist <= 6 then
            curHum.Jump = false
            if curHum.Sit then
                break
            end
        elseif curHum.Sit and curDist > 6 then
            JumpOnceIfSittingForTween(curHum, curRoot, targetPos, abortDistance or 3)
        end
        if curDist <= (abortDistance or 3) then
            break
        end

        if curDist > (lastDist + 20) then
            State.LagbackCount += 1
            if State.LagbackCount >= 2 then
                StopTween()
                if conn then conn:Disconnect() end
                State.IsPausedForLagback = true
                State.CurrentTask = "Lagback detected! Thả tween 1s phục hồi tại verified spot..."
                if State.VerifiedSpot then curRoot.CFrame = State.VerifiedSpot end
                task.wait(1.0)
                State.LagbackCount = 0
                State.IsPausedForLagback = false
                return DirectLinearFlight(targetCF, abortDistance)
            end
        else
            if (os.clock() - verifiedTime) >= 0.5 then
                verifiedTime = os.clock()
                State.VerifiedSpot = curRoot.CFrame
                State.LagbackCount = 0
            end
        end
        lastDist = curDist
    end

    if conn then conn:Disconnect() end
    StopTween()
    return (root.Position - targetPos).Magnitude <= (abortDistance or 8)
end

local function TriggerNearbyPortalTouch(portalEdge)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or typeof(firetouchinterest) ~= "function" then return end

    pcall(function()
        if portalEdge.GateZone then
            local mapFolder = workspace:FindFirstChild("Map")
            local zoneFolder = mapFolder and mapFolder:FindFirstChild(portalEdge.GateZone)
            local teleC = zoneFolder and zoneFolder:FindFirstChild("MapTeleportC")
            local colorPart = teleC and teleC:FindFirstChild("Color")
            if colorPart and colorPart:IsA("BasePart") then
                firetouchinterest(hrp, colorPart, 0)
                task.wait(0.03)
                firetouchinterest(hrp, colorPart, 1)
            end
        end

        local parts = workspace:GetPartBoundsInRadius(portalEdge.Gate, 25)
        for _, part in ipairs(parts) do
            if part:FindFirstChildOfClass("TouchTransmitter") then
                firetouchinterest(hrp, part, 0)
                task.wait(0.03)
                firetouchinterest(hrp, part, 1)
            end
        end
    end)
end

local function ExecutePortalStep(portalEdge)
    local gateCF = CFrame.new(portalEdge.Gate)
    State.CurrentTask = string.format("🌀 Smart Portal: Bay tới [%s]...", portalEdge.Name)

    local reachedGate = DirectLinearFlight(gateCF, 4)
    if not reachedGate then return false end

    State.IsPortalTransition = true
    State.CurrentTargetPos = portalEdge.ExitArrival

    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(portalEdge.Gate)
        task.wait(0.08)
    end

    State.CurrentTask = string.format("🌀 Đang xuyên qua cổng [%s]...", portalEdge.Name)
    for attempt = 1, 5 do
        local curRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not curRoot then break end

        if (curRoot.Position - portalEdge.ExitArrival).Magnitude <= 350 or (curRoot.Position - portalEdge.Gate).Magnitude > 250 then
            break
        end

        curRoot.CFrame = CFrame.new(portalEdge.Gate + Vector3.new(0, (attempt % 2 == 0 and 1.5 or -1.5), 0))
        TriggerNearbyPortalTouch(portalEdge)
        if CommF then
            pcall(function()
                CommF:InvokeServer("requestEntrance", portalEdge.RemoteExit)
            end)
        end
        task.wait(0.18)
    end

    local waitTicks = 0
    local success = false
    repeat
        task.wait(0.08)
        waitTicks += 1
        root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root and ((root.Position - portalEdge.ExitArrival).Magnitude <= 350 or (root.Position - portalEdge.Gate).Magnitude > 250) then
            success = true
            break
        end
    until not root or waitTicks >= 20

    State.LastPortalTick = os.clock()
    task.wait(0.15)
    State.IsPortalTransition = false
    return success
end

local function SmartNavigate(targetInput)
    if not State.Running or not State.AutoEnabled or State.IsPausedForLagback then return false end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end

    local targetCF = (typeof(targetInput) == "CFrame" and targetInput) or CFrame.new(targetInput)
    local targetPos = targetCF.Position
    local directDist = (root.Position - targetPos).Magnitude
    if IsTargetTradeSeat(targetPos) and directDist <= 6 and hum.Sit then
        hum.Jump = false
        return true
    end
    if directDist <= 3 and (not hum.Sit or IsTargetTradeSeat(targetPos)) then
        return true
    end

    if not EnsureRealKidInactiveBeforeTween("SmartNavigate") then
        return false
    end

    JumpOnceIfSittingForTween(hum, root, targetPos, 3)

    local usedPairs = {}
    local hopCount = 0
    local maxHops = #BIDIRECTIONAL_PORTAL_PAIRS + 1

    while State.Running and State.AutoEnabled and hopCount < maxHops do
        if not EnsureRealKidInactiveBeforeTween("SmartNavigate Portal") then
            return false
        end
        root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then return false end

        local nextPortal = CalculateNextOptimalPortal(root.Position, targetPos, usedPairs)
        if not nextPortal then
            break
        end

        usedPairs[nextPortal.PairId] = true
        hopCount += 1

        local portalOk = ExecutePortalStep(nextPortal)
        if not portalOk then
            break
        end
    end

    State.IsPortalTransition = false
    return DirectLinearFlight(targetCF, 3)
end

local function TweenTo(targetInput, yieldUntilArrived)
    if not EnsureRealKidInactiveBeforeTween("TweenTo") then
        return false
    end
    if yieldUntilArrived then
        return SmartNavigate(targetInput)
    else
        task.spawn(function() SmartNavigate(targetInput) end)
        return true
    end
end

-- ==============================================================================
-- HOOK SMART PORTAL 2 CHIỀU (BAO GỒM TIKI <-> SEA CASTLE) VÀO HÀM _tp CỦA REALKID
-- ==============================================================================
local IsExecutingPortalHook = false

local function SetupRealKidPortalHook()
    -- Không can thiệp Tween/Portal vào _tp khi RealKid đang hoạt động để tránh xung đột lagback với RealKid
    State.RealKidTpHooked = true
end

-- ==============================================================================
-- KIỂM TRA GACHA RANDOM FRUIT COOLDOWN & ROLL FRUIT
-- ==============================================================================
local function CheckRandomFruitCooldown()
    RefreshRemotes()
    if not GachaNetworkRF then
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        GachaNetworkRF = net and net:FindFirstChild("RF/GachaNetworkRF")
    end
    if not GachaNetworkRF then
        return 0, true
    end

    local ok, result = pcall(function()
        return GachaNetworkRF:InvokeServer({
            Context = "Check",
            BoxName = "ZiolesGacha"
        })
    end)

    State.GachaCheckedOnce = true
    if ok and result and result.Cooldown and result.Cooldown.TimeEnds then
        State.GachaTimeEnds = tonumber(result.Cooldown.TimeEnds) or 0
        local currentTime = workspace:GetServerTimeNow()
        local remaining = math.max(0, math.floor(State.GachaTimeEnds - currentTime))
        State.GachaCanRoll = (remaining <= 0)
        return remaining, State.GachaCanRoll
    else
        State.GachaTimeEnds = 0
        State.GachaCanRoll = true
        return 0, true
    end
end

local function RollRandomFruitNow()
    RefreshRemotes()
    if not GachaNetworkRF then return false end
    State.CurrentTask = "🎲 Đang chạy Random Fruit (ZiolesGacha) [Host & Clone đã chung Server]..."
    local ok = pcall(function()
        local args = {
            {
                Context = "Purchase",
                BoxName = "ZiolesGacha"
            }
        }
        GachaNetworkRF:InvokeServer(unpack(args))
    end)
    task.wait(0.8)
    CheckRandomFruitCooldown()
    return ok
end

-- ==============================================================================
-- QUẢN LÝ FILE TIMEOUT 30 PHÚT & NHẬN/TRẢ QUEST DOJO ĐỒNG THỜI
-- ==============================================================================
local function ReadTimeoutSessions()
    EnsureDirectory(CFG.FolderName)
    local raw = SafeReadFile(CFG.TimeoutFile)
    if raw ~= "" then
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(data) == "table" then
            return data
        end
    end
    return {}
end

local function WriteTimeoutSessions(data)
    EnsureDirectory(CFG.FolderName)
    SafeWriteFile(CFG.TimeoutFile, HttpService:JSONEncode(data))
end

local function GetAccountTimeoutTimestamp()
    local data = ReadTimeoutSessions()
    local ts = tonumber(data[LocalPlayer.Name])
    local customCD = tonumber(data[LocalPlayer.Name .. "_CooldownSec"]) or CFG.TimeoutCooldownSec
    local reason = data[LocalPlayer.Name .. "_Reason"]
    return ts, customCD, reason
end

local function SetAccountTimeoutNow(customCooldownSec, reason)
    local data = ReadTimeoutSessions()
    data[LocalPlayer.Name] = os.time()
    data[LocalPlayer.Name .. "_CooldownSec"] = tonumber(customCooldownSec) or CFG.TimeoutCooldownSec
    data[LocalPlayer.Name .. "_Reason"] = reason or "DOJO_TIMEOUT"
    WriteTimeoutSessions(data)
    State.IsTimeoutCooldown = true
end

local function ClearAccountTimeout()
    local data = ReadTimeoutSessions()
    if data[LocalPlayer.Name] ~= nil or data[LocalPlayer.Name .. "_CooldownSec"] ~= nil then
        data[LocalPlayer.Name] = nil
        data[LocalPlayer.Name .. "_CooldownSec"] = nil
        data[LocalPlayer.Name .. "_Reason"] = nil
        WriteTimeoutSessions(data)
    end
    State.IsTimeoutCooldown = false
end

local function IsBlacklistedFromOrangeBackHelp()
    local data = ReadTimeoutSessions()
    local blTime = tonumber(data[LocalPlayer.Name .. "_OrangeBackHelpBL"])
    if blTime then
        local cd = CFG.OrangeTradeErrorCooldownSec or 21600
        if (os.time() - blTime) < cd then
            return true, cd - (os.time() - blTime)
        else
            data[LocalPlayer.Name .. "_OrangeBackHelpBL"] = nil
            WriteTimeoutSessions(data)
        end
    end
    return false, 0
end

local function SetOrangeBackHelpBlacklist6h()
    local data = ReadTimeoutSessions()
    data[LocalPlayer.Name .. "_OrangeBackHelpBL"] = os.time()
    WriteTimeoutSessions(data)
end

-- Hook Notification rút gọn để bắt "Internal trading error."
local LastNotifText, LastNotifTick = "", 0
local NotifHookedMap = setmetatable({}, { __mode = "k" })
task.spawn(function()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
    if not playerGui then return end
    local function hook(inst)
        if not inst or NotifHookedMap[inst] then return end
        if inst:IsA("TextLabel") and (inst:GetFullName():find("Notification") or inst:GetFullName():find("TranslationCapture")) then
            NotifHookedMap[inst] = true
            local function check()
                if not inst.Parent then return end
                local clean = tostring(inst.Text or ""):gsub("%b{}", ""):gsub("<[^>]+>", ""):match("^%s*(.-)%s*$")
                if clean and clean ~= "" and (clean ~= LastNotifText or tick() - LastNotifTick > 1) then
                    LastNotifText, LastNotifTick = clean, tick()
                    warn("[NOTIFICATION]: " .. clean)
                    if clean:lower():find("internal trading error") then
                        State.InternalTradeErrorDetected = true
                        State.LastInternalTradeErrorTick = os.clock()
                    end
                end
            end
            check()
            inst:GetPropertyChangedSignal("Text"):Connect(check)
        end
    end
    for _, v in ipairs(playerGui:GetDescendants()) do pcall(hook, v) end
    playerGui.DescendantAdded:Connect(function(v) pcall(hook, v) end)
end)

local function IsResponseTimeout(res)
    if type(res) == "table" then
        if res.Timeout == true or res.timeout == true then
            return true
        end
        local ok, encoded = pcall(function() return HttpService:JSONEncode(res) end)
        if ok and type(encoded) == "string" and encoded:lower():find('"timeout":true') then
            return true
        end
    elseif type(res) == "string" then
        if res:lower():find("timeout") then
            return true
        end
    end
    return false
end

local function InteractDojoTrainerQuest()
    RefreshRemotes()
    if not InteractDragonQuest then
        local modules = ReplicatedStorage:WaitForChild("Modules", 3)
        local net = modules and modules:WaitForChild("Net", 3)
        InteractDragonQuest = net and net:WaitForChild("RF/InteractDragonQuest", 3)
    end
    if not InteractDragonQuest then return false, nil end

    pcall(function()
        InteractDragonQuest:InvokeServer({ NPC = "Dojo Trainer", Command = "ClaimQuest" })
    end)
    task.wait(0.25)

    local ok, response = pcall(function()
        return InteractDragonQuest:InvokeServer({ NPC = "Dojo Trainer", Command = "RequestQuest" })
    end)
    task.wait(0.25)

    pcall(function()
        InteractDragonQuest:InvokeServer({ NPC = "Dojo Trainer", Command = "ClaimQuest" })
    end)

    if ok and IsResponseTimeout(response) then
        SetAccountTimeoutNow()
        return false, "TIMEOUT"
    end

    if ok and response ~= nil then
        local ts, cd, reason = GetAccountTimeoutTimestamp()
        if not (ts and reason == "INTERNAL_TRADE_ERROR" and (os.time() - ts) < cd) then
            ClearAccountTimeout()
        end
    end

    return true, response
end

-- ==============================================================================
-- KIỂM TRA INVENTORY (BELTS, SKULL GUITAR [MOVESET], RAINBOW SAVIOUR [SKIN])
-- & XỬ LÝ SEA 2 / SEA 3 + DOJO TIMEOUT COOLDOWN
-- ==============================================================================
local StartRealKidWithMode -- Forward declaration cho CheckAndHandleDojoTimeout

local Rep = game:GetService("ReplicatedStorage")
local ItemReplication = require(Rep:WaitForChild("ItemReplicationService"))
local KEYS = require(Rep.ItemReplicationService:WaitForChild("KEYS"))
local ItemId = require(Rep:WaitForChild("Economy"):WaitForChild("ItemId"))

-- Khôi phục quyền Executor (Identity 8) ngay sau khi gọi ModuleScript của game
local function RestoreThreadIdentity()
    local setId = (typeof(setthreadidentity) == "function" and setthreadidentity)
        or (typeof(set_thread_identity) == "function" and set_thread_identity)
        or (typeof(setidentity) == "function" and setidentity)
    if setId then
        pcall(setId, 8)
    end
end

-- Tự động đợi Service load xong dữ liệu túi đồ (chưa chọn team vẫn chạy chuẩn)
if not ItemReplication.IsInitialized then
    local tWait = os.clock()
    repeat task.wait(0.2) until ItemReplication.IsInitialized or (os.clock() - tWait > 10)
end
RestoreThreadIdentity()

local CachedItemIdData = {}
local function GetCachedItemData(itemId)
    if not itemId then return nil end
    local key = tostring(itemId)
    if CachedItemIdData[key] ~= nil then
        return CachedItemIdData[key]
    end
    local ok, data = pcall(function()
        return ItemId.getDataFromId(itemId):unwrap()
    end)
    RestoreThreadIdentity()
    if ok and data then
        CachedItemIdData[key] = data
        return data
    end
    return nil
end

-- Quét nhanh Skull Guitar (MOVESET) & Rainbow Saviour (SKIN) theo chuẩn DumpAllInventory
local function ScanInventoryForSpecialItems()
    if not ItemReplication.IsInitialized then
        local t0 = os.clock()
        repeat task.wait(0.2) until ItemReplication.IsInitialized or (os.clock() - t0 > 5)
    end

    local foundSgt = false
    local foundRainbow = false

    for _, keyBucket in ipairs({ KEYS.QUANTITY, KEYS.MOVESET, KEYS.SKIN }) do
        if keyBucket ~= nil then
            local okItems, items = pcall(function()
                return ItemReplication:GetItems(keyBucket)
            end)
            if okItems and type(items) == "table" then
                for _, item in pairs(items) do
                    local data = GetCachedItemData(item.ItemId)
                    if data then
                        local cat = tostring(data.Type or ""):upper()
                        local name = tostring(data.DisplayName or data.Name or data.StorageKey or "")
                        local sKey = tostring(data.StorageKey or "")
                        local lowName = name:lower()
                        local lowKey = sKey:lower()

                        -- Skull Guitar nằm trong mục MOVESET
                        if sKey == "Skull Guitar" or name == "Skull Guitar" or lowKey:find("skull guitar") or lowName:find("skull guitar") or lowKey:find("soul guitar") or lowName:find("soul guitar") then
                            foundSgt = true
                        end

                        -- Rainbow Saviour (Rainbow Haki) nằm trong mục SKIN
                        if sKey == "Rainbow Saviour" or name == "Rainbow Saviour" or lowKey:find("rainbow saviour") or lowName:find("rainbow saviour") or (cat == "SKIN" and lowName:find("rainbow")) then
                            foundRainbow = true
                        end
                    end
                end
            end
        end
    end

    RestoreThreadIdentity()

    -- Fallback kiểm tra thêm trong Character & Backpack
    pcall(function()
        for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") then
                        local low = item.Name:lower()
                        if low:find("skull guitar") or low:find("soul guitar") then
                            foundSgt = true
                        end
                    end
                end
            end
        end
    end)

    if foundSgt then State.HasSkullGuitar = true end
    if foundRainbow then State.HasRainbowHaki = true end
    return foundSgt, foundRainbow
end

-- Kiểm tra PlaceId Sea 2 & Sea 3
local SEA2_PLACE_IDS = {
    [4442272183] = true,
    [79091703265657] = true,
}

local SEA3_PLACE_IDS = {
    [7449423635] = true,
    [100117331123089] = true,
}

local function IsInSea2()
    return SEA2_PLACE_IDS[game.PlaceId] == true
end

local function IsInSea3()
    return SEA3_PLACE_IDS[game.PlaceId] == true
end

local LastTravelSea3Tick = 0
local function TeleportToSea3()
    if (os.clock() - LastTravelSea3Tick) < 8 then return end
    LastTravelSea3Tick = os.clock()
    StopTween()
    pcall(function()
        local args = { "TravelZou" }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end)
end

local function GetAccountSea2Recheck()
    local data = ReadTimeoutSessions()
    return data[LocalPlayer.Name .. "_Sea2Recheck"] == true
end

local function SetAccountSea2Recheck(flag)
    local data = ReadTimeoutSessions()
    if flag then
        data[LocalPlayer.Name .. "_Sea2Recheck"] = true
    else
        data[LocalPlayer.Name .. "_Sea2Recheck"] = nil
    end
    WriteTimeoutSessions(data)
end

local function ParseAndValidateGithubTimeoutUrl()
    local raw = tostring((typeof(getgenv) == "function" and getgenv().TimeoutGithubScript) or "")
    raw = raw:match("^%s*(.-)%s*$")
    if raw == "" then
        return nil, "Chưa cấu hình TimeoutGithubScript ở đầu script!"
    end

    -- Trích xuất URL từ chuỗi loadstring(game:HttpGet("..."))() hoặc lấy trực tiếp nếu là URL
    local url = raw:match("HttpGet%s*%(%s*[\"'](https?://[^\"']+)[\"']%s*%)")
        or raw:match("HttpGetAsync%s*%(%s*[\"'](https?://[^\"']+)[\"']%s*%)")
        or raw:match("^(https?://%S+)$")

    if not url then
        return nil, "TimeoutGithubScript bắt buộc phải là loadstring(game:HttpGet(\"https://raw.githubusercontent.com/...\"))()!"
    end

    if url:find("YOUR_USERNAME", 1, true) or url:find("YOUR_REPO", 1, true) or url:find("YOUR_TIMEOUT_SCRIPT", 1, true) then
        return nil, "Bạn chưa thay link GitHub custom của mình vào TimeoutGithubScript ở trên cùng!"
    end

    -- Chuyển đổi link github.com/.../blob/... sang raw.githubusercontent.com nếu dán link thường
    if url:match("^https?://github%.com/") then
        url = url:gsub("^https?://github%.com/([^/]+)/([^/]+)/blob/(.+)$", "https://raw.githubusercontent.com/%1/%2/%3")
    end

    -- Bắt buộc phải là link GitHub hợp lệ
    local isGithub = url:match("^https?://raw%.githubusercontent%.com/.+")
        or url:match("^https?://gist%.githubusercontent%.com/.+")
        or url:match("^https?://github%.com/.+")

    if not isGithub then
        return nil, "Bắt buộc phải sử dụng link GitHub (raw.githubusercontent.com) cho TimeoutGithubScript!"
    end

    return url, nil
end

local function CheckAndHandleDojoTimeout()
    local lastTimeout, activeCooldownSec = GetAccountTimeoutTimestamp()
    activeCooldownSec = tonumber(activeCooldownSec) or CFG.TimeoutCooldownSec

    -- TRƯỜNG HỢP 1: ĐANG CÓ MỐC TIMEOUT TRONG FILE
    if lastTimeout then
        local elapsed = os.time() - lastTimeout
        if elapsed < activeCooldownSec then
            State.IsTimeoutCooldown = true
            local remain = activeCooldownSec - elapsed
            local mins = math.floor(remain / 60)
            local secs = remain % 60

            local githubUrl, errReason = ParseAndValidateGithubTimeoutUrl()
            if not githubUrl then
                StopTween()
                State.CurrentTask = string.format(
                    "⛔ TIME OUT DOJO (%02dp%02ds): [LỖI CONFIG] %s",
                    mins, secs, tostring(errReason)
                )
                return true
            end

            if not State.CustomTimeoutScriptLoaded then
                State.CustomTimeoutScriptLoaded = true
                StopTween()
                State.CurrentTask = string.format(
                    "⛔ TIME OUT DOJO (%02dp%02ds): Đang khởi chạy loadstring GitHub custom...",
                    mins, secs
                )
                task.spawn(function()
                    pcall(function()
                        loadstring(game:HttpGet(githubUrl))()
                    end)
                end)
            else
                State.CurrentTask = string.format(
                    "⛔ TIME OUT DOJO (%02dp%02ds): Đang chạy script GitHub custom...",
                    mins, secs
                )
            end
            return true
        else
            -- Đã hết thời gian chờ Timeout
            local wasInTimeoutCooldown = (State.IsTimeoutCooldown == true)
            State.IsTimeoutCooldown = true
            if IsInSea2() then
                SetAccountSea2Recheck(true)
                State.CurrentTask = "⏰ Đã hết thời gian Timeout nhưng đang ở Sea 2 -> Đang Tele về Sea 3..."
                TeleportToSea3()
                return true
            end

            -- Khi từ Timeout Dojo sang hết CD hoặc script custom/RealKid đang chạy -> Phải Hop Low để refresh tiến trình
            if wasInTimeoutCooldown or IsAnyRealKidActive() then
                State.IsTimeoutCooldown = false
                State.CustomTimeoutScriptLoaded = false
                if typeof(SetAccountSea2Recheck) == "function" then
                    SetAccountSea2Recheck(true)
                end
                State.CurrentTask = "⏰ Đã hết thời gian Timeout Dojo -> Đang Hop Low để refresh tiến trình..."
                HopLowPlayerServer()
                task.wait(3)
                return true
            end

            State.CurrentTask = "⏰ Đã qua thời gian Timeout! Bay tới Dojo Trainer kiểm tra lại..."
            if TweenTo(CFG.DojoTrainerPos, true) then
                local ok, res = InteractDojoTrainerQuest()
                SetAccountSea2Recheck(false)
                if res == "TIMEOUT" then
                    State.CurrentTask = "⛔ Vẫn còn Timeout! Đã cập nhật lại mốc thời gian trong file..."
                    return true
                elseif ok then
                    ClearAccountTimeout()
                    State.IsTimeoutCooldown = false
                    State.CurrentTask = "✅ Hết Timeout Dojo! Đã xóa acc khỏi timeoutsession -> Đang Hop Low Server..."
                    HopLowPlayerServer()
                    task.wait(3)
                    return true
                end
            end
            return true
        end
    end

    -- TRƯỜNG HỢP 2: KHÔNG TRONG THỜI GIAN CHỜ TIMEOUT DOJO
    State.IsTimeoutCooldown = false

    -- Nếu không trong Timeout Dojo mà acc lại đang ở Sea 2 -> Bất thường! Phải Tele về Sea 3
    if IsInSea2() then
        SetAccountSea2Recheck(true)
        State.CurrentTask = "⚠️ BẤT THƯỜNG: Không trong Timeout Dojo nhưng acc đang ở Sea 2 -> Đang Tele về Sea 3..."
        TeleportToSea3()
        return true
    end

    -- Khi vừa từ Sea 2 bất thường Tele về Sea 3 -> Tween lại chỗ Dojo Trainer để check lại nhiệm vụ
    if IsInSea3() and GetAccountSea2Recheck() then
        State.CurrentTask = "🏃 Đã từ Sea 2 về lại Sea 3 -> Tween tới Dojo Trainer kiểm tra lại nhiệm vụ..."
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            SetAccountSea2Recheck(false)
            if res == "TIMEOUT" then
                State.CurrentTask = "⛔ Phát hiện còn Timeout khi kiểm tra lại Dojo Trainer! Đã lưu mốc 30 phút..."
                return true
            end
        else
            return true
        end
    end

    return false
end

local function CheckVolcanic()
    return State.CurrentVolcanicMagnet or 0
end

local function GetMaterialCount(matName)
    if matName == "Volcanic Magnet" then return State.CurrentVolcanicMagnet or 0 end
    if matName == "Dinosaur Bones" or matName == "Dino Bone" then return State.CurrentDinoBones or 0 end
    if matName == "Dragon Egg" then return State.CurrentDragonEgg or 0 end
    if matName == "Fire Flower" then return State.CurrentFireFlower or 0 end
    return 0
end

local function GetDragonTalonMastery()
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            local dt = container:FindFirstChild("Dragon Talon")
            if dt and dt:IsA("Tool") then
                local lvl = dt:FindFirstChild("Level")
                if lvl then
                    State.DragonTalonMastery = tonumber(lvl.Value) or 0
                    -- Tự động Hop Low để refresh RealKid khi đủ 500 Mastery Dragon Talon
                    if State and State.RealKidStarted and State.DragonTalonMastery >= 500 and not State.IsHoppingLowServer then
                        local isFarmingDT = State.FarmingDragonTalonMastery
                            or State.RealKidMode == "FarmDragonTalonMastery"
                            or State.RealKidMode == "FarmBones"
                            or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "dragon talon"))
                        if isFarmingDT then
                            State.CurrentTask = string.format("🐉 Dragon Talon đã đạt %d/500 Mastery! Đang Hop Low để refresh RealKid...", State.DragonTalonMastery)
                            task.spawn(HopLowPlayerServer)
                        end
                    end
                    return State.DragonTalonMastery, true
                end
            end
        end
    end
    return State.DragonTalonMastery or 0, false
end

-- ==============================================================================
-- CƠ CHẾ KIỂM TRA ASK KILLED TIKI BOSS & CHẠY REALKID HOP ĐỘC LẬP
-- ==============================================================================
local function InvokeAskKilledTikiBoss()
    RefreshRemotes()
    local rf = SubmarineWorkerSpeak
    if not rf then
        local modules = ReplicatedStorage:WaitForChild("Modules", 3)
        local net = modules and modules:WaitForChild("Net", 3)
        rf = net and net:WaitForChild("RF/SubmarineWorkerSpeak", 3)
        SubmarineWorkerSpeak = rf
    end
    if not rf then return nil end

    local done, result = false, nil
    task.spawn(function()
        local ok, res = pcall(function()
            return rf:InvokeServer("AskKilledTikiBoss")
        end)
        if ok then result = res end
        done = true
    end)

    local start = os.clock()
    while not done and (os.clock() - start) < 2.0 do
        task.wait(0.05)
    end

    if result == true then
        State.TikiBossKilled = true
    end
    return result
end

local function SaveRealKidHopConfig(destinationBoss)
    local dest = destinationBoss or CFG.RealKidHopDestination
    local visited = { ["a0dac3aa-9f79-4e23-9c16-1ad117b44640"] = true }

    local existingRaw = SafeReadFile(CFG.RealKidHopConfigPath)
    if existingRaw ~= "" then
        local ok, existingData = pcall(function() return HttpService:JSONDecode(existingRaw) end)
        if ok and type(existingData) == "table" and type(existingData.VisitedJobs) == "table" then
            for k, v in pairs(existingData.VisitedJobs) do
                visited[k] = v
            end
        end
    end

    local hopConfig = {
        VisitedJobs         = visited,
        PortalEnabled       = true,
        RaceV4Enabled       = false,
        WeaponCategory      = "Melee",
        SearchEnabled       = true,
        DebugEnabled        = false,
        FruitWebhookEnabled = false,
        WebhookEnabled      = false,
        AttackEnabled       = true,
        PullLeverEnabled    = false,
        FruitEnabled        = false,
        RandomEnabled       = false,
        Destination         = dest,
        RaidEnabled         = false,
        GunHeight           = 35,
        AttackHeight        = 30,
        GhostFruitEnabled   = false,
        SearchPause         = 10,
        BerryEnabled        = false,
        BuyLegendaryEnabled = false,
        RaceV3Enabled       = false,
        BossEnabled         = true,
        StoreEnabled        = true,
        KenEnabled          = false,
        WebhookAddress      = "",
        MovementSpeed       = 200,
        AuraEnabled         = true,
        InitialSide         = "Marines",
        ChestEnabled        = false,
        AutoLoadEnabled     = false,
        Language            = "Tiếng Việt"
    }

    SafeWriteFile(CFG.RealKidHopConfigPath, HttpService:JSONEncode(hopConfig))
end

local function StartRealKidHop(destinationBoss)
    local dest = destinationBoss or CFG.RealKidHopDestination
    SaveRealKidHopConfig(dest)
    if State.RealKidHopStarted then return end

    -- Nếu RealKid Main hoặc RealKid Hop đang chạy thì không được phép tự tween, bắt buộc Hop Low để refresh
    if IsAnyRealKidActive() then
        if not EnsureRealKidInactiveBeforeTween("Pre-Tween Tiki Outpost") then
            return
        end
    end

    -- Bắt buộc Pre-Tween đến Tiki Outpost (-16641.51, 243.31, 435.38) trước khi chạy RealKidHop farm Tyrant
    local tikiCF = CFG.TikiOutpostPreHopPos or CFrame.new(-16641.51, 243.31, 435.38)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local dist = (hrp.Position - tikiCF.Position).Magnitude
    if dist > 25 then
        State.CurrentTask = string.format("✈️ Đang Pre-Tween tới Tiki Outpost (%d studs) trước khi bật RealKidHop [%s]...", math.floor(dist), tostring(dest))
        if not TweenTo(tikiCF, true) then
            return
        end
        char = LocalPlayer.Character
        hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp or (hrp.Position - tikiCF.Position).Magnitude > 35 then
            return
        end
    end

    if State.RealKidHopStarted then return end
    State.RealKidHopStarted = true
    State.CurrentTask = string.format("🚀 Đã tới Tiki Outpost! Đang khởi chạy RealKidHop [%s]...", tostring(dest))

    task.spawn(function()
        getgenv().Key = CFG.RealKidKey
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/RealKidHop.lua"))()
        end)
    end)
end

-- ==============================================================================
-- QUÉT TÚI ĐỒ VÀ TRẠNG THÁI DOJO BELT (ĐẶT TRÊN ĐỂ TRÁNH LỖI NIL VALUE)
-- ==============================================================================
local GetOwnedBelts

GetOwnedBelts = function()
    local owned = {}
    local hasAnyData = false
    local foundBones = false
    local foundMagnet = false
    local foundEmber = false
    local foundScale = false
    local foundFlower = false
    local foundEgg = false

    if not ItemReplication.IsInitialized then
        repeat task.wait(0.2) until ItemReplication.IsInitialized
    end

    -- 1. Quét qua ItemReplicationService
    local okItems, items = pcall(function()
        return ItemReplication:GetItems(KEYS.QUANTITY)
    end)

    if okItems and type(items) == "table" then
        for _, item in pairs(items) do
            hasAnyData = true
            local data = GetCachedItemData(item.ItemId)
            if data then
                local name = data.DisplayName or data.Name or data.StorageKey or ""
                local sKey = data.StorageKey or ""
                local val = tonumber(item.Value or 1) or 1

                if name:find("Dojo Belt") or sKey:find("Dojo Belt") or name:find("Belt") then
                    for _, bName in ipairs(ALL_BELTS) do
                        if name:find(bName) or sKey:find(bName) then
                            owned[bName] = true
                        end
                    end
                end

                if name:find("Dinosaur Bone") or name:find("Dino Bone") or sKey == "Dino Bone" or sKey == "Dinosaur Bones" then
                    State.CurrentDinoBones = val
                    foundBones = true
                end

                if sKey == "Volcanic Magnet" or name:find("Volcanic Magnet") then
                    State.CurrentVolcanicMagnet = val
                    foundMagnet = true
                end

                if name:find("Dragon Egg") or sKey:find("Dragon Egg") or name:lower():find("dragon egg") or sKey:lower():find("dragon egg") then
                    State.CurrentDragonEgg = val
                    foundEgg = true
                end

                if name:find("Fire Flower") or sKey:find("Fire Flower") or name:lower():find("fire flower") or sKey:lower():find("fire flower") then
                    State.CurrentFireFlower = val
                    foundFlower = true
                end
                if name:find("Blaze Ember") or sKey == "Blaze Ember" then
                    State.CurrentBlazeEmber = val
                    foundEmber = true
                end
                if name:find("Dragon Scale") or sKey == "Dragon Scale" then
                    State.CurrentDragonScale = val
                    foundScale = true
                end
                if name == "Dragonheart" or sKey == "Dragonheart" then
                    State.HasDragonheart = true
                end
                if name == "Dragonstorm" or sKey == "Dragonstorm" then
                    State.HasDragonstorm = true
                end
                if name == "Skull Guitar" or sKey == "Skull Guitar" or name:lower():find("skull guitar") or sKey:lower():find("skull guitar") then
                    State.HasSkullGuitar = true
                end
                if name == "Rainbow Saviour" or sKey == "Rainbow Saviour" or name:lower():find("rainbow saviour") or sKey:lower():find("rainbow saviour") then
                    State.HasRainbowHaki = true
                end
            end
        end
    end

    -- Quét thêm KEYS.MOVESET cho Dragonheart, Dragonstorm và Skull Guitar
    pcall(function()
        local moveItems = ItemReplication:GetItems(KEYS.MOVESET)
        if type(moveItems) == "table" then
            for _, mItem in pairs(moveItems) do
                local mData = GetCachedItemData(mItem.ItemId)
                if mData then
                    local mName = mData.DisplayName or mData.Name or mData.StorageKey or ""
                    local mKey = mData.StorageKey or ""
                    if mName == "Dragonheart" or mKey == "Dragonheart" then
                        State.HasDragonheart = true
                    elseif mName == "Dragonstorm" or mKey == "Dragonstorm" then
                        State.HasDragonstorm = true
                    elseif mName == "Skull Guitar" or mKey == "Skull Guitar" or tostring(mName):lower():find("skull guitar") or tostring(mKey):lower():find("skull guitar") then
                        State.HasSkullGuitar = true
                    end
                end
            end
        end
    end)

    RestoreThreadIdentity()

    -- 2. Quét thêm Backpack & Character (Bọc pcall chống lỗi Instance capability)
    pcall(function()
        for _, container in ipairs({ LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    hasAnyData = true
                    if item:IsA("Tool") and item.Name:lower():find("belt") then
                        for _, bName in ipairs(ALL_BELTS) do
                            if item.Name:lower():find(bName:lower()) then
                                owned[bName] = true
                            end
                        end
                    end
                end
            end
        end
    end)

    if not foundBones and hasAnyData then State.CurrentDinoBones = 0 end
    if not foundMagnet and hasAnyData then State.CurrentVolcanicMagnet = 0 end
    if not foundEmber and hasAnyData then State.CurrentBlazeEmber = 0 end
    if not foundScale and hasAnyData then State.CurrentDragonScale = 0 end
    if not foundFlower and hasAnyData then State.CurrentFireFlower = 0 end
    if not foundEgg and hasAnyData then State.CurrentDragonEgg = 0 end

    if not hasAnyData then
        return {}, nil, false
    end

    local statusMap = {}
    local needed = nil
    for _, bName in ipairs(ALL_BELTS) do
        local isOwned = owned[bName] == true
        statusMap[bName] = isOwned
        if not isOwned and not needed then
            needed = bName
        end
    end

    needed = needed or "Completed (Max Belt)"

    -- Chỉ lưu dữ liệu thuần vào State, để RenderStepped tự vẽ lên UI
    State.BeltStatusMap = statusMap
    State.CurrentNeededBelt = needed

    return statusMap, needed, true
end

-- ==============================================================================
-- LOAD NHÂN VẬT NHANH (QUÉT TÚI ĐỒ TRƯỚC KHI CHỌN TEAM)
-- ==============================================================================
local function WaitForFastPlayerLoad()
    State.CurrentTask = "⚡ Đang đồng bộ túi đồ (ItemReplication)..."
    if not ItemReplication.IsInitialized then
        repeat task.wait(0.2) until ItemReplication.IsInitialized or not State.Running
    end

    -- Quét túi đồ ngay cả khi chưa chọn Team (hàm GetOwnedBelts đã sẵn sàng)
    GetOwnedBelts()

    State.CurrentTask = "⚡ Đang chọn Team..."
    if LocalPlayer.Team == nil or (LocalPlayer.Team.Name ~= "Marines" and LocalPlayer.Team.Name ~= "Pirates") then
        RefreshRemotes()
        if CommF then
            pcall(function() CommF:InvokeServer("SetTeam2", "Marines") end)
        end
    end

    State.CurrentTask = "⚡ Đang đợi Character xuất hiện..."
    repeat
        task.wait(0.05)
    until not State.Running or (
        LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    )

    GetDragonTalonMastery()
    CheckRandomFruitCooldown()
    State.PlayerLoadedTime = os.clock()
    State.ServerJoinClock = os.clock()
    State.PlayerFullyLoaded = true
    State.CurrentTask = "✅ Đã tải xong nhân vật & quét túi đồ thành công!"
end

-- Luồng ngầm cập nhật Cooldown Gacha mỗi 5 giây
task.spawn(function()
    while State.Running do
        if State.IsKeyValid and State.PlayerFullyLoaded then
            pcall(CheckRandomFruitCooldown)
        end
        task.wait(5)
    end
end)

-- ==============================================================================
-- GIAO DIỆN NGƯỜI DÙNG (UI V6.2: SERVER HOP 1H CD + VOLCANIC MAGNET + DINO BONES)
-- ==============================================================================
for _, p in ipairs({ typeof(gethui) == "function" and gethui(), CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
    pcall(function()
        if p and p:FindFirstChild("DojoUltimateBridgeUI") then
            p.DojoUltimateBridgeUI:Destroy()
        end
    end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DojoUltimateBridgeUI"
ScreenGui.ResetOnSpawn = false
local uiParent = LocalPlayer:WaitForChild("PlayerGui", 10) or (typeof(gethui) == "function" and gethui()) or CoreGui
pcall(function() ScreenGui.Parent = uiParent end)

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 370, 0, 425)
MainFrame.Position = UDim2.new(0, 25, 0.5, -202)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local UIStroke = Instance.new("UIStroke", MainFrame)
UIStroke.Color = Color3.fromRGB(255, 140, 0)
UIStroke.Thickness = 1.5

local TitleLabel = Instance.new("TextLabel", MainFrame)
TitleLabel.Size = UDim2.new(1, -20, 0, 22)
TitleLabel.Position = UDim2.new(0, 10, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🥋 DOJO & DRACO AUTO MASTER V6.2 (190 STUDS/S)"
TitleLabel.TextColor3 = Color3.fromRGB(255, 175, 45)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local PingLabel = Instance.new("TextLabel", MainFrame)
PingLabel.Size = UDim2.new(1, -20, 0, 18)
PingLabel.Position = UDim2.new(0, 10, 0, 30)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = "⚡ Ping: 0 ms"
PingLabel.TextColor3 = Color3.fromRGB(110, 220, 255)
PingLabel.Font = Enum.Font.GothamSemibold
PingLabel.TextSize = 12
PingLabel.TextXAlignment = Enum.TextXAlignment.Left

local IdleLabel = Instance.new("TextLabel", MainFrame)
IdleLabel.Size = UDim2.new(1, -20, 0, 18)
IdleLabel.Position = UDim2.new(0, 10, 0, 48)
IdleLabel.BackgroundTransparency = 1
IdleLabel.Text = "⏳ Idle: 0s"
IdleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
IdleLabel.Font = Enum.Font.Gotham
IdleLabel.TextSize = 12
IdleLabel.TextXAlignment = Enum.TextXAlignment.Left

local ServerHopCDLabel = Instance.new("TextLabel", MainFrame)
ServerHopCDLabel.Size = UDim2.new(1, -20, 0, 18)
ServerHopCDLabel.Position = UDim2.new(0, 10, 0, 66)
ServerHopCDLabel.BackgroundTransparency = 1
ServerHopCDLabel.Text = "🕒 Server Hop CD (2h): 120:00 (7200s)"
ServerHopCDLabel.TextColor3 = Color3.fromRGB(130, 230, 255)
ServerHopCDLabel.Font = Enum.Font.GothamSemibold
ServerHopCDLabel.TextSize = 12
ServerHopCDLabel.TextXAlignment = Enum.TextXAlignment.Left

local BoneLabel = Instance.new("TextLabel", MainFrame)
BoneLabel.Size = UDim2.new(0.5, -12, 0, 18)
BoneLabel.Position = UDim2.new(0, 10, 0, 84)
BoneLabel.BackgroundTransparency = 1
BoneLabel.Text = "🦴 Dino Bones: 0"
BoneLabel.TextColor3 = Color3.fromRGB(255, 210, 120)
BoneLabel.Font = Enum.Font.GothamSemibold
BoneLabel.TextSize = 11
BoneLabel.TextXAlignment = Enum.TextXAlignment.Left

local DragonEggLabel = Instance.new("TextLabel", MainFrame)
DragonEggLabel.Size = UDim2.new(0.5, -14, 0, 18)
DragonEggLabel.Position = UDim2.new(0.5, 4, 0, 84)
DragonEggLabel.BackgroundTransparency = 1
DragonEggLabel.Text = "🥚 Dragon Egg: 0"
DragonEggLabel.TextColor3 = Color3.fromRGB(120, 255, 150)
DragonEggLabel.Font = Enum.Font.GothamSemibold
DragonEggLabel.TextSize = 11
DragonEggLabel.TextXAlignment = Enum.TextXAlignment.Left

local FireFlowerLabel = Instance.new("TextLabel", MainFrame)
FireFlowerLabel.Size = UDim2.new(1, -20, 0, 18)
FireFlowerLabel.Position = UDim2.new(0, 10, 0, 102)
FireFlowerLabel.BackgroundTransparency = 1
FireFlowerLabel.Text = "🌸 Fire Flower: 0"
FireFlowerLabel.TextColor3 = Color3.fromRGB(255, 140, 180)
FireFlowerLabel.Font = Enum.Font.GothamSemibold
FireFlowerLabel.TextSize = 12
FireFlowerLabel.TextXAlignment = Enum.TextXAlignment.Left

local VolcanicMagnetLabel = Instance.new("TextLabel", MainFrame)
VolcanicMagnetLabel.Size = UDim2.new(1, -20, 0, 18)
VolcanicMagnetLabel.Position = UDim2.new(0, 10, 0, 120)
VolcanicMagnetLabel.BackgroundTransparency = 1
VolcanicMagnetLabel.Text = "🧲 Volcanic Magnet: Không (0)"
VolcanicMagnetLabel.TextColor3 = Color3.fromRGB(255, 130, 130)
VolcanicMagnetLabel.Font = Enum.Font.GothamSemibold
VolcanicMagnetLabel.TextSize = 12
VolcanicMagnetLabel.TextXAlignment = Enum.TextXAlignment.Left

local GachaLabel = Instance.new("TextLabel", MainFrame)
GachaLabel.Size = UDim2.new(1, -20, 0, 18)
GachaLabel.Position = UDim2.new(0, 10, 0, 138)
GachaLabel.BackgroundTransparency = 1
GachaLabel.Text = "🎲 Random Fruit CD: Đang kiểm tra..."
GachaLabel.TextColor3 = Color3.fromRGB(180, 255, 180)
GachaLabel.Font = Enum.Font.GothamSemibold
GachaLabel.TextSize = 12
GachaLabel.TextXAlignment = Enum.TextXAlignment.Left

local BeltsContainer = Instance.new("Frame", MainFrame)
BeltsContainer.Size = UDim2.new(1, -20, 0, 100)
BeltsContainer.Position = UDim2.new(0, 10, 0, 160)
BeltsContainer.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
Instance.new("UICorner", BeltsContainer).CornerRadius = UDim.new(0, 6)

local BeltsLayout = Instance.new("UIGridLayout", BeltsContainer)
BeltsLayout.CellSize = UDim2.new(0.48, 0, 0, 20)
BeltsLayout.CellPadding = UDim2.new(0.04, 0, 0, 4)

BeltBadges = {}
for _, bName in ipairs(ALL_BELTS) do
    local bLabel = Instance.new("TextLabel", BeltsContainer)
    bLabel.BackgroundTransparency = 1
    bLabel.Font = Enum.Font.Gotham
    bLabel.TextSize = 11
    bLabel.TextXAlignment = Enum.TextXAlignment.Left
    bLabel.Text = string.format("• %s: ...", bName)
    bLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    BeltBadges[bName] = bLabel
end

local CurrentTaskLabel = Instance.new("TextLabel", MainFrame)
CurrentTaskLabel.Size = UDim2.new(1, -20, 0, 100)
CurrentTaskLabel.Position = UDim2.new(0, 10, 0, 268)
CurrentTaskLabel.BackgroundTransparency = 1
CurrentTaskLabel.Text = "Khởi tạo hệ thống..."
CurrentTaskLabel.TextColor3 = Color3.fromRGB(140, 255, 170)
CurrentTaskLabel.Font = Enum.Font.Gotham
CurrentTaskLabel.TextSize = 12
CurrentTaskLabel.TextWrapped = true
CurrentTaskLabel.TextXAlignment = Enum.TextXAlignment.Left
CurrentTaskLabel.TextYAlignment = Enum.TextYAlignment.Top

local UnloadBtn = Instance.new("TextButton", MainFrame)
UnloadBtn.Size = UDim2.new(1, -20, 0, 32)
UnloadBtn.Position = UDim2.new(0, 10, 1, -40)
UnloadBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
UnloadBtn.Text = "UNLOAD SCRIPT"
UnloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
UnloadBtn.Font = Enum.Font.GothamBold
UnloadBtn.TextSize = 12
Instance.new("UICorner", UnloadBtn).CornerRadius = UDim.new(0, 6)

local function CleanupScript()
    State.Running = false
    if SteppedConn then pcall(function() SteppedConn:Disconnect() end) end
    if RenderSteppedConn then pcall(function() RenderSteppedConn:Disconnect() end) end
    StopTween()
    if type(StopVolcanoTween) == "function" then StopVolcanoTween() end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:FindFirstChild("__DojoFlightStabilizer") then
        pcall(function() hrp.__DojoFlightStabilizer:Destroy() end)
    end
    pcall(function() ScreenGui:Destroy() end)
end

if typeof(getgenv) == "function" then
    getgenv()._DojoMasterV62Unload = CleanupScript
end

UnloadBtn.MouseButton1Click:Connect(CleanupScript)

-- ==============================================================================
-- GIÁM SÁT PING, IDLE (TẮT IDLE HOP KHI BLUE BELT), SERVER 1H CD, MAGNET, BONES
-- ==============================================================================
local LastUiRenderTick = 0
local function FindNearbyTerrorShark(maxRadius)
    maxRadius = maxRadius or 2000
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, 0, 0 end

    for _, container in ipairs({ workspace:FindFirstChild("Enemies"), workspace }) do
        if container then
            for _, mob in ipairs(container:GetChildren()) do
                if mob:IsA("Model") then
                    local nameLow = mob.Name:lower()
                    if nameLow:find("terrorshark") or nameLow:find("terror shark") then
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        local mRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
                        if hum and hum.Health > 0 and mRoot then
                            local dist = (hrp.Position - mRoot.Position).Magnitude
                            if dist <= maxRadius then
                                local pct = math.clamp(math.floor((hum.Health / math.max(1, hum.MaxHealth)) * 100), 0, 100)
                                return mob, pct, dist
                            end
                        end
                    end
                end
            end
        end
    end
    return nil, 0, 0
end

local RenderSteppedConn
RenderSteppedConn = RunService.RenderStepped:Connect(function()
    if not State.Running then
        if RenderSteppedConn then RenderSteppedConn:Disconnect() end
        return
    end

    local nowClock = os.clock()
    local elapsed = nowClock - LastUiRenderTick
    if elapsed < 0.2 then return end -- Khóa cứng toàn bộ hàm chỉ chạy 5 lần/giây (0.2s)
    LastUiRenderTick = nowClock

    if not State.IsKeyValid then
        UIStroke.Color = Color3.fromRGB(231, 76, 60)
        TitleLabel.Text = "⛔ DOJO & DRACO AUTO MASTER - SAI KEY DRACO!"
        TitleLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
        CurrentTaskLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        CurrentTaskLabel.Text = "❌ SAI KEY DRACO! Vui lòng nhập đúng getgenv().KeyDraco ở script ngoài trước khi chạy.\n(Toàn bộ chức năng đã bị khóa, bấm UNLOAD SCRIPT để đóng UI)"
        return
    end

    -- =========================================================================
    -- 1. GIÁM SÁT PING THỜI GIAN THỰC & AUTO HOP KHI PING CAO (LUÔN CHẠY KỂ CẢ V7)
    -- =========================================================================
    local ping = 0
    local okStats, val = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if okStats and val then
        ping = math.floor(val)
    else
        local okMethod, p = pcall(function()
            return LocalPlayer:GetNetworkPing() * 1000
        end)
        if okMethod and p then
            ping = math.floor(p)
        end
    end
    State.CurrentPing = ping

    -- Cơ chế Ping Hop mới (Không tính lúc đang load nhân vật):
    -- 1. Ping > 5000ms liên tục trong 10s -> Hop Low Server
    -- 2. Ping > 1000ms liên tục trong 60s (1 phút) không ngắt quãng (nếu <= 1000ms thì reset timer về 0 ngay) -> Hop Low Server
    if State.PlayerFullyLoaded and (os.clock() - State.PlayerLoadedTime) > 10 then
        if ping > 5000 then
            State.HighPing5000Duration = (State.HighPing5000Duration or 0) + elapsed
            if State.HighPing5000Duration >= 10 then
                State.HighPing5000Duration = 0
                State.HighPing1000Duration = 0
                State.CurrentTask = string.format("🌐 Ping > 5000ms trong 10s liên tục (%d ms) -> Đang Hop Low Server...", ping)
                task.spawn(HopLowPlayerServer)
            end
        else
            State.HighPing5000Duration = 0
        end

        if ping > 1000 then
            State.HighPing1000Duration = (State.HighPing1000Duration or 0) + elapsed
            if State.HighPing1000Duration >= 60 then
                State.HighPing1000Duration = 0
                State.CurrentTask = string.format("🌐 Ping > 1000ms trong 60s liên tiếp không ngắt quãng (%d ms) -> Đang Hop Low Server...", ping)
                task.spawn(HopLowPlayerServer)
            end
        else
            -- Nếu Ping xuống <= 1000ms ngắt quãng -> Reset bộ đếm về 0 ngay lập tức
            State.HighPing1000Duration = 0
        end
    end

    -- =========================================================================
    -- 2. ĐẾM NGƯỢC 2 TIẾNG Ở TRONG SERVER (7200s) (LUÔN CHẠY CHO CẢ V6.2 VÀ V7)
    -- =========================================================================
    local serverElapsed = os.clock() - State.ServerJoinClock
    local serverRemain = math.max(0, math.floor(CFG.MaxServerStaySec - serverElapsed))
    if State.PlayerFullyLoaded and serverRemain <= 0 then
        if not State.IsHoppingLowServer and (os.clock() - (State.LastServerLimitHopTry or 0)) >= 8 then
            State.LastServerLimitHopTry = os.clock()
            State.ServerLimitHopped = true
            State.CurrentTask = "🕒 Đã ở trong Server đủ 2 tiếng (7200s) -> Đang Hop Low Server..."
            if State.V7UISwitched and V7Labels and V7Labels.Task then
                V7Labels.Task.Text = "Trạng thái: " .. tostring(State.CurrentTask)
            end
            task.spawn(function()
                HopLowPlayerServer()
            end)
        end
    end

    -- =========================================================================
    -- 2B. KIỂM TRA NẾU CHẠY REALKID MAIN CÓ CONFIG AUTO FULLY PREHISTORIC ISLAND
    --     MÀ Ở GẦN UZOTH <= 4000 STUDS TÍCH LŨY ĐỦ 15 PHÚT (900S) -> HOP LOW
    -- =========================================================================
    local isPrehistoricConfigActive = State.RealKidStarted and (
        State.RealKidPrehistoricActive == true
        or State.RealKidMode == "Prehistoric"
        or State.RealKidMode == "DragoV1"
        or State.RealKidMode == "DragoV3"
        or _G.AutoPrehistoricFully == true
    )
    if State.PlayerFullyLoaded and isPrehistoricConfigActive then
        local cChar = LocalPlayer.Character
        local cHrp = cChar and cChar:FindFirstChild("HumanoidRootPart")
        if cHrp then
            local uzothPos = (CFG.UzothPos and CFG.UzothPos.Position) or Vector3.new(5661.898, 1210.877, 863.176)
            local distToUzoth = (cHrp.Position - uzothPos).Magnitude
            if distToUzoth <= 4000 then
                State.UzothNearAccumulatedSec = (State.UzothNearAccumulatedSec or 0) + elapsed
                if State.UzothNearAccumulatedSec >= 900 then
                    State.UzothNearAccumulatedSec = 0
                    State.CurrentTask = "⚠️ Ở gần Uzoth (<= 4000 studs) tích lũy đủ 15 phút (900s) khi chạy Auto Prehistoric -> Đang Hop Low Server..."
                    if State.V7UISwitched and V7Labels and V7Labels.Task then
                        V7Labels.Task.Text = "Trạng thái: " .. tostring(State.CurrentTask)
                    end
                    task.spawn(HopLowPlayerServer)
                end
            end
        end
    else
        State.UzothNearAccumulatedSec = 0
    end

    -- =========================================================================
    -- 2C. KIỂM TRA FARM MASTERY DRAGON TALON ĐẠT >= 500 TRONG KHI CHẠY REALKID
    -- =========================================================================
    if State.PlayerFullyLoaded and State.RealKidStarted and not State.IsHoppingLowServer then
        local isFarmingDT = State.FarmingDragonTalonMastery
            or State.RealKidMode == "FarmDragonTalonMastery"
            or State.RealKidMode == "FarmBones"
            or (State.CurrentTask and string.find(string.lower(tostring(State.CurrentTask)), "dragon talon"))
        if isFarmingDT then
            local dtMas, hasDT = GetDragonTalonMastery()
            if hasDT and dtMas >= 500 then
                State.CurrentTask = string.format("🐉 Dragon Talon đạt %d/500 Mastery khi chạy RealKid -> Đang Hop Low để refresh RealKid...", dtMas)
                task.spawn(HopLowPlayerServer)
            end
        end
    end

    -- =========================================================================
    -- 3. GIÁM SÁT IDLE (LUÔN CHẠY KỂ CẢ V7)
    -- =========================================================================
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local isDoingBlueBelt = (State.CurrentNeededBelt == "Blue") or (State.BackHelpMode == "Blue")

    if hrp and hum and hum.Health > 0 then
        if isDoingBlueBelt then
            State.IdleSeconds = 0
            State.LastMovePosition = hrp.Position
        elseif hum.Sit then
            State.IdleSeconds = 0
            State.LastMovePosition = hrp.Position
        else
            local moved = (hrp.Position - State.LastMovePosition).Magnitude
            if moved <= 1.5 then
                State.IdleSeconds = (State.IdleSeconds or 0) + elapsed
            else
                State.IdleSeconds = 0
                State.LastMovePosition = hrp.Position
            end

            if State.IdleSeconds >= 60 then
                State.IdleSeconds = 0
                if (State.IdleResetCount or 0) < 1 then
                    State.IdleResetCount = 1
                    State.CurrentTask = "⚠️ Đã Idle đủ 60s (Lần 1) -> Reset nhân vật! Nếu Idle 60s lần 2 sẽ Hop Low..."
                    pcall(function()
                        hum.Health = 0
                        if char then char:BreakJoints() end
                    end)
                else
                    State.IdleResetCount = 0
                    State.CurrentTask = "🌐 Đã Idle đủ 60s (Lần 2 sau khi Reset) -> Đang Hop Low Server..."
                    HopLowPlayerServer()
                end
            end
        end
    end

    -- =========================================================================
    -- 4. NẾU ĐÃ CHUYỂN SANG GIAO DIỆN V7 -> CẬP NHẬT UI V7 VÀ DỪNG CẬP NHẬT UI CŨ
    -- =========================================================================
    if State.V7UISwitched then
        if V7Labels and V7Labels.PingServer then
            local shHours = math.floor(serverRemain / 3600)
            local shDisplayMins = math.floor((serverRemain % 3600) / 60)
            local shSecs = serverRemain % 60
            V7Labels.PingServer.Text = string.format("⚡ Ping: %d ms | ⏳ Idle: %.0fs | 🕒 Hop CD: %02d:%02d:%02d", ping, State.IdleSeconds or 0, shHours, shDisplayMins, shSecs)
            if ping > 500 then
                V7Labels.PingServer.TextColor3 = Color3.fromRGB(255, 90, 90)
            elseif ping > 150 then
                V7Labels.PingServer.TextColor3 = Color3.fromRGB(255, 160, 50)
            else
                V7Labels.PingServer.TextColor3 = Color3.fromRGB(130, 230, 255)
            end
        end
        return
    end

    -- =========================================================================
    -- 5. CÁC CẬP NHẬT GIAO DIỆN DÀNH RIÊNG CHO V6.2 (KHI CHƯA QUA V7)
    -- =========================================================================
    local isDoingRedBelt = (State.CurrentNeededBelt == "Red") and (State.BackHelpMode == nil)
    local isDoingDracoV3 = (State.FarmingDracoV3 == true) or (State.RealKidMode == "DragoV3")

    if isDoingRedBelt or isDoingDracoV3 then
        local tsMob, tsPct, tsDist = FindNearbyTerrorShark(2000)
        if tsMob then
            State.TerrorSharkDetected = true
            State.TerrorSharkHPText = string.format("\n🦈 [TERRORSHARK CÁCH %.0f STUDS]: %d%% HP", tsDist, tsPct)
        else
            if State.TerrorSharkDetected then
                State.TerrorSharkDetected = false
                State.TerrorSharkHPText = ""
                if State.RealKidStarted and not State.ServerLimitHopped then
                    State.ServerLimitHopped = true
                    State.CurrentTask = "🦈 Terrorshark đã bị tiêu diệt / biến mất! Đang Hop Low Server..."
                    task.spawn(HopLowPlayerServer)
                end
            end
        end
    else
        State.TerrorSharkDetected = false
        State.TerrorSharkHPText = ""
    end

    CurrentTaskLabel.Text = tostring(State.CurrentTask or "") .. (State.TerrorSharkHPText or "")

    -- 1. Cập nhật Dinosaur Bones, Egg, Fire Flower UI
    if State.InitialDinoBones ~= nil then
        local gained = math.max(0, State.CurrentDinoBones - State.InitialDinoBones)
        BoneLabel.Text = string.format("🦴 Bones: %d (+%d/3)", State.CurrentDinoBones, gained)
    else
        BoneLabel.Text = string.format("🦴 Bones: %d", State.CurrentDinoBones)
    end

    if State.InitialDragonEgg ~= nil then
        local gainedEgg = math.max(0, State.CurrentDragonEgg - State.InitialDragonEgg)
        DragonEggLabel.Text = string.format("🥚 Egg: %d (+%d)", State.CurrentDragonEgg, gainedEgg)
    else
        DragonEggLabel.Text = string.format("🥚 Egg: %d", State.CurrentDragonEgg)
    end

    if State.InitialFireFlower ~= nil then
        local gainedFlower = math.max(0, State.CurrentFireFlower - State.InitialFireFlower)
        FireFlowerLabel.Text = string.format("🌸 Fire Flower: %d (+%d)", State.CurrentFireFlower, gainedFlower)
    else
        FireFlowerLabel.Text = string.format("🌸 Fire Flower: %d", State.CurrentFireFlower)
    end

    -- 2. Cập nhật đếm ngược 2h UI V6.2
    local shHours = math.floor(serverRemain / 3600)
    local shDisplayMins = math.floor((serverRemain % 3600) / 60)
    local shSecs = serverRemain % 60
    ServerHopCDLabel.Text = string.format("🕒 Server Hop CD (2h): %02d:%02d:%02d (%ds)", shHours, shDisplayMins, shSecs, serverRemain)
    if serverRemain <= 300 then
        ServerHopCDLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
    else
        ServerHopCDLabel.TextColor3 = Color3.fromRGB(130, 230, 255)
    end

    -- 3. Cập nhật Volcanic Magnet UI
    if State.CurrentVolcanicMagnet >= 1 then
        VolcanicMagnetLabel.Text = string.format("🧲 Volcanic Magnet: ĐÃ CÓ (%d)", State.CurrentVolcanicMagnet)
        VolcanicMagnetLabel.TextColor3 = Color3.fromRGB(110, 255, 130)
    else
        VolcanicMagnetLabel.Text = "🧲 Volcanic Magnet: CHƯA CÓ (0)"
        VolcanicMagnetLabel.TextColor3 = Color3.fromRGB(255, 130, 130)
    end

    -- 3b. Cập nhật 8 Đai UI
    if State.BeltStatusMap and State.CurrentNeededBelt then
        for _, bName in ipairs(ALL_BELTS) do
            local badge = BeltBadges[bName]
            if badge then
                if State.BeltStatusMap[bName] then
                    badge.Text = string.format("• %s: [ĐÃ CÓ]", bName)
                    badge.TextColor3 = Color3.fromRGB(100, 255, 120)
                elseif State.CurrentNeededBelt == bName then
                    badge.Text = string.format("• %s: [CẦN LÀM]", bName)
                    badge.TextColor3 = Color3.fromRGB(255, 215, 0)
                else
                    badge.Text = string.format("• %s: [CHƯA MỞ]", bName)
                    badge.TextColor3 = Color3.fromRGB(140, 140, 140)
                end
            end
        end
    end

    -- 4. Cập nhật Random Fruit CD UI
    if not State.GachaCheckedOnce then
        GachaLabel.Text = "🎲 Random Fruit CD: Đang kiểm tra..."
        GachaLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    else
        local rem = 0
        if State.GachaTimeEnds > 0 then
            rem = math.max(0, math.floor(State.GachaTimeEnds - workspace:GetServerTimeNow()))
        end
        if rem <= 0 then
            GachaLabel.Text = "🎲 Random Fruit: Có thể Roll ngay! (00:00:00)"
            GachaLabel.TextColor3 = Color3.fromRGB(110, 255, 130)
        else
            local hours = math.floor(rem / 3600)
            local mins = math.floor((rem % 3600) / 60)
            local secs = rem % 60
            GachaLabel.Text = string.format("🎲 Random Fruit CD: %02d:%02d:%02d (%ds)", hours, mins, secs, rem)
            GachaLabel.TextColor3 = Color3.fromRGB(255, 190, 80)
        end
    end

    -- 5. Cập nhật Ping Label V6.2 UI
    PingLabel.Text = string.format("⚡ Ping: %d ms", ping)
    if ping > 500 then
        PingLabel.TextColor3 = Color3.fromRGB(231, 76, 60)
    elseif ping > 150 then
        PingLabel.TextColor3 = Color3.fromRGB(255, 160, 50)
    elseif ping >= 80 then
        PingLabel.TextColor3 = Color3.fromRGB(241, 196, 15)
    else
        PingLabel.TextColor3 = Color3.fromRGB(46, 204, 113)
    end

    -- 6. Cập nhật Idle Label V6.2 UI (Chỉ giữ Reset 60s lần 1 & Hop Low 60s lần 2, đã bỏ nhảy 5s)
    if hrp and hum and hum.Health > 0 then
        if isDoingBlueBelt then
            IdleLabel.TextColor3 = Color3.fromRGB(110, 220, 255)
            IdleLabel.Text = "⏳ Idle: Tạm tắt Idle Hop (Đang làm Blue Belt)"
        elseif hum.Sit then
            if SIT_FULL_NOCLIP_BELTS and SIT_FULL_NOCLIP_BELTS[State.CurrentNeededBelt] and State.BackHelpMode == nil then
                IdleLabel.TextColor3 = Color3.fromRGB(110, 255, 190)
                IdleLabel.Text = string.format("⏳ Idle: 0s (Đang ngồi + Full Noclip %s Belt)", tostring(State.CurrentNeededBelt))
            else
                IdleLabel.TextColor3 = Color3.fromRGB(120, 220, 150)
                IdleLabel.Text = "⏳ Idle: 0s (Đang ngồi)"
            end
        else
            if State.IdleSeconds >= 55 then
                IdleLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
                if (State.IdleResetCount or 0) < 1 then
                    IdleLabel.Text = string.format("⚠️ Đã idle %.0f giây, chuẩn bị Reset lần 1 tại giây thứ 60!", State.IdleSeconds)
                else
                    IdleLabel.Text = string.format("⚠️ Đã idle %.0f giây (Sau Reset lần 1), chuẩn bị Hop Low tại giây 60!", State.IdleSeconds)
                end
            else
                IdleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
                IdleLabel.Text = string.format("⏳ Idle: %.0fs (Reset: %d/1)", State.IdleSeconds, State.IdleResetCount or 0)
            end
        end
    end
end)

-- ==============================================================================
-- QUẢN LÝ FILE PHÒNG CHUNG & CƠ CHẾ BACK-HELP (ORANGE BELT & BLUE BELT)
-- ==============================================================================
local function ReadJsonRoomFile(filePath)
    local raw = SafeReadFile(filePath)
    if raw ~= "" then
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(data) == "table" then
            data.Rooms = data.Rooms or {}
            data.Inventories = data.Inventories or {}
            data.CompletedUsers = data.CompletedUsers or {}
            return data
        end
    end
    return { Rooms = {}, Inventories = {}, CompletedUsers = {} }
end

local function WriteJsonRoomFile(filePath, data)
    SafeWriteFile(filePath, HttpService:JSONEncode(data))
end

local function CleanExpiredRoomNodes(data, now)
    for _, room in pairs(data.Rooms) do
        if room.Host and (now - (room.Host.Heartbeat or 0)) > CFG.OfflineTimeout then
            room.Host = nil
        end
        if room.Clone and (now - (room.Clone.Heartbeat or 0)) > CFG.OfflineTimeout then
            room.Clone = nil
        end
    end
end

-- Đánh dấu tài khoản đã hoàn thành Belt vào file để Back-Helper biết và hủy Role
local function MarkMyBeltCompletedInFile(filePath)
    EnsureDirectory(CFG.FolderName)
    local myName = LocalPlayer.Name
    local now = os.time()
    local data = ReadJsonRoomFile(filePath)
    local changed = false

    CleanExpiredRoomNodes(data, now)

    for _, room in pairs(data.Rooms) do
        local isMyNormalRoom = false
        if room.Host and room.Host.Name == myName and not room.Host.IsBackHelp then
            isMyNormalRoom = true
            room.Host = nil
        end
        if room.Clone and room.Clone.Name == myName and not room.Clone.IsBackHelp then
            isMyNormalRoom = true
            room.Clone = nil
        end
        if isMyNormalRoom then
            room.Completed = true
            data.CompletedUsers[myName] = now
            changed = true
        end
    end

    if changed then
        WriteJsonRoomFile(filePath, data)
        if State.BackHelpMode ~= "Orange" and State.CurrentNeededBelt ~= "Orange" and type(EnsureUnsitFromTradeSeat) == "function" then
            pcall(EnsureUnsitFromTradeSeat)
        end
    end
end

-- Xóa Role Back-Help của bản thân khi người được giúp đã nhận được Belt
local function ClearMyBackHelpRoleInFile(filePath)
    EnsureDirectory(CFG.FolderName)
    local myName = LocalPlayer.Name
    local data = ReadJsonRoomFile(filePath)
    local changed = false

    for rId, room in pairs(data.Rooms) do
        if room.Host and room.Host.Name == myName and room.Host.IsBackHelp then
            room.Host = nil
            changed = true
        end
        if room.Clone and room.Clone.Name == myName and room.Clone.IsBackHelp then
            room.Clone = nil
            changed = true
        end
        if room.Host == nil and room.Clone == nil then
            data.Rooms[rId] = nil
            changed = true
        end
    end

    if changed then
        WriteJsonRoomFile(filePath, data)
    end
end

-- Tìm kiếm hoặc duy trì phòng Back-Help (Mình làm Clone, Acc đứng 1 mình làm Host)
local function FindOrMaintainBackHelpRoom(filePath, clonePrefix)
    EnsureDirectory(CFG.FolderName)
    local myName = LocalPlayer.Name
    local now = os.time()
    local data = ReadJsonRoomFile(filePath)

    CleanExpiredRoomNodes(data, now)

    -- Nếu acc đang bị Blacklist Back-Help Orange 6 tiếng -> Hủy role trong phòng để acc khác vào thay và đi làm việc riêng
    if filePath == CFG.OrangeRoomsFile and type(IsBlacklistedFromOrangeBackHelp) == "function" and IsBlacklistedFromOrangeBackHelp() then
        local changedBL = false
        for rId, room in pairs(data.Rooms) do
            if room.Host and room.Host.Name == myName and room.Host.IsBackHelp then
                room.Host = nil
                changedBL = true
            end
            if room.Clone and room.Clone.Name == myName and room.Clone.IsBackHelp then
                room.Clone = nil
                changedBL = true
            end
            if room.Host == nil and room.Clone == nil then
                data.Rooms[rId] = nil
                changedBL = true
            end
        end
        if changedBL then
            WriteJsonRoomFile(filePath, data)
        end
        return nil, nil, nil, nil
    end

    -- 1. Kiểm tra xem mình đã đang Back-Help trong phòng nào chưa
    for rId, room in pairs(data.Rooms) do
        local myNode = (room.Host and room.Host.Name == myName and room.Host)
            or (room.Clone and room.Clone.Name == myName and room.Clone)

        if myNode and myNode.IsBackHelp then
            local otherNode = (room.Host and room.Host.Name ~= myName and room.Host)
                or (room.Clone and room.Clone.Name ~= myName and room.Clone)
            local helpeeName = room.HelpeeName or (otherNode and otherNode.Name)

            -- Nếu người được giúp đã hoàn thành Belt hoặc đã thoát quá hạn -> Hủy role Back-Help!
            if room.Completed == true
                or (helpeeName and data.CompletedUsers[helpeeName] ~= nil)
                or (otherNode == nil)
                or (otherNode and otherNode.IsBackHelp)
            then
                if room.Host and room.Host.Name == myName then room.Host = nil end
                if room.Clone and room.Clone.Name == myName then room.Clone = nil end
                if room.Host == nil and room.Clone == nil then data.Rooms[rId] = nil end
                WriteJsonRoomFile(filePath, data)
                if type(EnsureUnsitFromTradeSeat) == "function" then
                    pcall(EnsureUnsitFromTradeSeat)
                end
                return nil, nil, nil, nil
            end

            myNode.Heartbeat = now
            myNode.JobId = tostring(game.JobId)
            local assignedRole = (room.Host and room.Host.Name == myName) and ("Host" .. rId) or (clonePrefix .. rId)
            WriteJsonRoomFile(filePath, data)
            return data, tonumber(rId), assignedRole, helpeeName
        end
    end

    -- 2. Quét tìm tài khoản đang đứng 1 mình không có cặp (và không phải Back-Helper)
    for rId, room in pairs(data.Rooms) do
        if not room.Completed then
            local hasHost = (room.Host ~= nil)
            local hasClone = (room.Clone ~= nil)

            if hasHost and not hasClone and not room.Host.IsBackHelp and room.Host.Name ~= myName then
                -- Acc đứng 1 mình đang là Host -> Mình vào làm Clone
                local helpeeName = room.Host.Name
                data.CompletedUsers[helpeeName] = nil
                room.HelpeeName = helpeeName
                room.Clone = {
                    Name       = myName,
                    JobId      = tostring(game.JobId),
                    Heartbeat  = now,
                    FruitCount = 0,
                    IsBackHelp = true
                }
                WriteJsonRoomFile(filePath, data)
                return data, tonumber(rId), clonePrefix .. rId, helpeeName

            elseif not hasHost and hasClone and not room.Clone.IsBackHelp and room.Clone.Name ~= myName then
                -- Acc đứng 1 mình đang ở vị trí Clone -> Chuyển acc đó lên làm Host, mình vào làm Clone!
                local loneNode = room.Clone
                local helpeeName = loneNode.Name
                data.CompletedUsers[helpeeName] = nil
                room.HelpeeName = helpeeName
                room.Host = loneNode
                room.Clone = {
                    Name       = myName,
                    JobId      = tostring(game.JobId),
                    Heartbeat  = now,
                    FruitCount = 0,
                    IsBackHelp = true
                }
                WriteJsonRoomFile(filePath, data)
                return data, tonumber(rId), clonePrefix .. rId, helpeeName
            end
        end
    end

    WriteJsonRoomFile(filePath, data)
    return nil, nil, nil, nil
end

-- Đăng ký phòng cho tài khoản đang làm nhiệm vụ chính thức (Không phải Back-Help)
local function RegisterAndSyncRoomRole(filePath, clonePrefix)
    EnsureDirectory(CFG.FolderName)
    local myName = LocalPlayer.Name
    local now = os.time()
    local data = ReadJsonRoomFile(filePath)

    CleanExpiredRoomNodes(data, now)
    data.CompletedUsers[myName] = nil

    local assignedRoom, assignedRole = nil, nil
    for rId, room in pairs(data.Rooms) do
        if room.Host and room.Host.Name == myName then
            assignedRoom = tonumber(rId)
            assignedRole = "Host" .. rId
            room.Host.Heartbeat = now
            room.Host.JobId = tostring(game.JobId)
            room.Host.IsBackHelp = false
            room.Completed = false
            break
        elseif room.Clone and room.Clone.Name == myName then
            assignedRoom = tonumber(rId)
            assignedRole = clonePrefix .. rId
            room.Clone.Heartbeat = now
            room.Clone.JobId = tostring(game.JobId)
            room.Clone.IsBackHelp = false
            room.Completed = false
            break
        end
    end

    if not assignedRole then
        local roomIdx = 1
        while true do
            local rStr = tostring(roomIdx)
            if not data.Rooms[rStr] then data.Rooms[rStr] = {} end
            local room = data.Rooms[rStr]
            if room.Completed and room.Host == nil and room.Clone == nil then
                room.Completed = false
                room.Stage = 1
            end
            if not room.Host then
                room.Host = { Name = myName, JobId = tostring(game.JobId), Heartbeat = now, FruitCount = 0, IsBackHelp = false }
                room.Completed = false
                assignedRoom = roomIdx
                assignedRole = "Host" .. roomIdx
                break
            elseif not room.Clone then
                room.Clone = { Name = myName, JobId = tostring(game.JobId), Heartbeat = now, FruitCount = 0, IsBackHelp = false }
                room.Completed = false
                assignedRoom = roomIdx
                assignedRole = clonePrefix .. roomIdx
                break
            end
            roomIdx = roomIdx + 1
        end
    end

    WriteJsonRoomFile(filePath, data)
    return data, assignedRoom, assignedRole
end

-- ==============================================================================
-- LOGIC ORANGE BELT (HỖ TRỢ CẢ CHẾ ĐỘ THƯỜNG & BACK-HELP KHÔNG CẦN QUEST DOJO)
-- ==============================================================================
local function BuildOwnedFruitLookup(itemsList)
    local lookup = {}
    for _, item in ipairs(itemsList or {}) do
        if type(item) == "table" then
            local count = tonumber(item.Count or item.Quantity or 1) or 1
            if count > 0 then
                if item.ItemId ~= nil then lookup[tostring(item.ItemId)] = true end
                if item.Name ~= nil then lookup[tostring(item.Name):lower()] = true end
            end
        end
    end
    return lookup
end

local function IsFruitInOtherInventory(fruitEntry, otherLookup)
    if not fruitEntry or not otherLookup then return false end
    if fruitEntry.ItemId ~= nil and otherLookup[tostring(fruitEntry.ItemId)] then return true end
    if fruitEntry.Name ~= nil and otherLookup[tostring(fruitEntry.Name):lower()] then return true end
    return false
end

local function GetTradableUniqueFruits(sourceItems, receiverLookup)
    local valid = {}
    local seenIds = {}

    for _, item in ipairs(sourceItems or {}) do
        if type(item) == "table" and item.ItemId ~= nil then
            local idStr = tostring(item.ItemId)
            local price = tonumber(item.Price or item.Value) or 0
            local count = tonumber(item.Count or item.Quantity or 1) or 1

            if price > 0 and count > 0 and not seenIds[idStr] then
                if not IsFruitInOtherInventory(item, receiverLookup) then
                    seenIds[idStr] = true
                    table.insert(valid, {
                        ItemId = item.ItemId,
                        IdStr  = idStr,
                        Price  = price
                    })
                end
            end
        end
    end

    table.sort(valid, function(a, b)
        if a.Price ~= b.Price then return a.Price < b.Price end
        return a.IdStr < b.IdStr
    end)

    return valid
end

local function BuildFruitSubsets(validFruits, maxSize)
    local subsets = {}
    local n = math.min(#validFruits, 18)

    for i = 1, n do
        table.insert(subsets, { Ids = { validFruits[i].ItemId }, Total = validFruits[i].Price, Count = 1 })
    end
    if maxSize >= 2 then
        for i = 1, n - 1 do
            for j = i + 1, n do
                table.insert(subsets, {
                    Ids = { validFruits[i].ItemId, validFruits[j].ItemId },
                    Total = validFruits[i].Price + validFruits[j].Price,
                    Count = 2
                })
            end
        end
    end
    if maxSize >= 3 then
        for i = 1, n - 2 do
            for j = i + 1, n - 1 do
                for k = j + 1, n do
                    table.insert(subsets, {
                        Ids = { validFruits[i].ItemId, validFruits[j].ItemId, validFruits[k].ItemId },
                        Total = validFruits[i].Price + validFruits[j].Price + validFruits[k].Price,
                        Count = 3
                    })
                end
            end
        end
    end
    if maxSize >= 4 then
        for i = 1, n - 3 do
            for j = i + 1, n - 2 do
                for k = j + 1, n - 1 do
                    for l = k + 1, n do
                        table.insert(subsets, {
                            Ids = { validFruits[i].ItemId, validFruits[j].ItemId, validFruits[k].ItemId, validFruits[l].ItemId },
                            Total = validFruits[i].Price + validFruits[j].Price + validFruits[k].Price + validFruits[l].Price,
                            Count = 4
                        })
                    end
                end
            end
        end
    end
    return subsets
end

local function CalculateCrossInventoryTradePlan(myItems, theirItems)
    local myLookup    = BuildOwnedFruitLookup(myItems)
    local theirLookup = BuildOwnedFruitLookup(theirItems)

    local myValidFruits    = GetTradableUniqueFruits(myItems, theirLookup)
    local theirValidFruits = GetTradableUniqueFruits(theirItems, myLookup)

    if #myValidFruits == 0 or #theirValidFruits == 0 then return nil, nil end

    local bestMyList, bestTheirList = nil, nil
    local minDiffRatio = math.huge

    for _, m in ipairs(myValidFruits) do
        for _, t in ipairs(theirValidFruits) do
            local diff = math.abs(m.Price - t.Price)
            local maxP = math.max(m.Price, t.Price)
            if maxP > 0 then
                local ratio = diff / maxP
                if ratio <= 0.4 and ratio < minDiffRatio then
                    minDiffRatio = ratio
                    bestMyList = { m.ItemId }
                    bestTheirList = { t.ItemId }
                end
            end
        end
    end

    if bestMyList and bestTheirList then return bestMyList, bestTheirList end

    local mySubsets    = BuildFruitSubsets(myValidFruits, 4)
    local theirSubsets = BuildFruitSubsets(theirValidFruits, 4)

    for _, s1 in ipairs(mySubsets) do
        for _, s2 in ipairs(theirSubsets) do
            local diff = math.abs(s1.Total - s2.Total)
            local maxP = math.max(s1.Total, s2.Total)
            if maxP > 0 then
                local ratio = diff / maxP
                if ratio <= 0.4 and ratio < minDiffRatio then
                    minDiffRatio = ratio
                    bestMyList = s1.Ids
                    bestTheirList = s2.Ids
                end
            end
        end
    end

    return bestMyList, bestTheirList
end

local function ForceJumpOutSeat(hum)
    if not hum then return end
    hum.Sit = false
    hum.Jump = true
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end

local function RemoveMyNormalOrangeRoomNode()
    EnsureDirectory(CFG.FolderName)
    local myName = LocalPlayer.Name
    local data = ReadJsonRoomFile(CFG.OrangeRoomsFile)
    local changed = false
    for rId, room in pairs(data.Rooms) do
        if room.Host and room.Host.Name == myName and not room.Host.IsBackHelp then
            room.Host = nil
            changed = true
        end
        if room.Clone and room.Clone.Name == myName and not room.Clone.IsBackHelp then
            room.Clone = nil
            changed = true
        end
        if room.Host == nil and room.Clone == nil then
            data.Rooms[rId] = nil
            changed = true
        end
    end
    if changed then
        WriteJsonRoomFile(CFG.OrangeRoomsFile, data)
    end
end

local function HasRecentInternalTradeError()
    if State.InternalTradeErrorDetected and State.LastInternalTradeErrorTick then
        if (os.clock() - State.LastInternalTradeErrorTick) <= 20 then
            return true
        else
            State.InternalTradeErrorDetected = false
        end
    end
    return false
end

local function HandleOrangeInternalTradeError(isBackHelp, helpeeName)
    State.InternalTradeErrorDetected = false
    State.LastInternalTradeErrorTick = 0
    State.HasAcceptedTrade = false
    State.WasSittingInTrade = false
    State.AddedFruitIds = {}
    State.AddedFruitCount = 0

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        ForceJumpOutSeat(hum)
    end
    EnsureUnsitFromTradeSeat()

    if isBackHelp then
        -- Acc Back-Help: Hủy role, blacklist Back-Help Orange 6 tiếng để acc khác vào thay, mình đi làm việc của mình
        SetOrangeBackHelpBlacklist6h()
        ClearMyBackHelpRoleInFile(CFG.OrangeRoomsFile)
        State.BackHelpMode = nil
        State.BackHelpTargetName = nil
        State.OrangeRoomId = nil
        State.OrangeRole = nil
        State.CurrentTask = string.format(
            "⛔ [BACK-HELP ORANGE] Bị Internal trading error! Đã hủy role & Blacklist Back-Help 6h (nhường slot cho acc khác giúp %s)...",
            tostring(helpeeName or "Host")
        )
    else
        -- Acc chính làm Orange Belt: Blacklist coi như CD Dojo 6 tiếng -> Đi làm onlysgt / Farm Scrap Metal
        RemoveMyNormalOrangeRoomNode()
        State.OrangeRoomId = nil
        State.OrangeRole = nil
        local cd6h = CFG.OrangeTradeErrorCooldownSec or 21600
        SetAccountTimeoutNow(cd6h, "INTERNAL_TRADE_ERROR")
        State.CurrentTask = "⛔ [ORANGE BELT] Bị Internal trading error! Đã Blacklist coi như CD Dojo 6 tiếng -> Chuyển sang chạy script GitHub custom Timeout..."
        CheckAndHandleDojoTimeout()
    end
end

local function HandleOrangeBeltWorkflow(isBackHelp, preloadedData, preloadedRoomId, preloadedRole, helpeeName)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    local prefixTag = isBackHelp and string.format("🤝 [BACK-HELP ORANGE -> %s]", tostring(helpeeName or "Host")) or "Orange Belt"

    -- Kiểm tra ngay nếu bị Internal trading error khi đang ngồi ghế (hoặc vừa bật khỏi ghế)
    if (hum.Sit or State.WasSittingInTrade or IsSittingNearTradeSeat(char, hrp, hum)) and HasRecentInternalTradeError() then
        HandleOrangeInternalTradeError(isBackHelp, helpeeName)
        return
    end

    if State.HasAcceptedTrade and State.WasSittingInTrade and not hum.Sit then
        task.wait(0.5)
        if HasRecentInternalTradeError() then
            HandleOrangeInternalTradeError(isBackHelp, helpeeName)
            return
        end
        State.HasAcceptedTrade = false
        State.WasSittingInTrade = false
        State.AddedFruitIds = {}
        State.AddedFruitCount = 0

        if isBackHelp then
            State.CurrentTask = string.format("%s: Đã bật khỏi ghế sau Accept! Đang chờ %s nhận Orange Belt...", prefixTag, tostring(helpeeName or "Host"))
            task.wait(2)
            return
        else
            State.CurrentTask = "✅ Đã bật khỏi ghế sau khi Accept -> Trade thành công! Bay về Dojo Trainer trả/nhận Quest..."
            if TweenTo(CFG.DojoTrainerPos, true) then
                InteractDojoTrainerQuest()
                task.wait(1.2)
                local beltStatus, _ = GetOwnedBelts()
                if beltStatus["Orange"] then
                    MarkMyBeltCompletedInFile(CFG.OrangeRoomsFile)
                    State.OrangeTradeCompleted = true
                end
            end
            return
        end
    end

    -- Khi Back-Help thì KHÔNG cần Request Quest Dojo
    if not isBackHelp and not State.OrangeQuestClaimed then
        State.CurrentTask = "Orange Belt: Bay đến Dojo Trainer nhận & claim quest..."
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            if res == "TIMEOUT" then return end
            if ok then
                State.OrangeQuestClaimed = true
            end
        end
        return
    end

    local data, roomId, role = preloadedData, preloadedRoomId, preloadedRole
    if not isBackHelp then
        data, roomId, role = RegisterAndSyncRoomRole(CFG.OrangeRoomsFile, "CloneTrade")
    end
    if not data or not roomId or not role then return end

    State.OrangeRoomId = roomId
    State.OrangeRole = role
    local room = data.Rooms[tostring(roomId)]
    if not room then return end

    local myTradeItems = {}
    RefreshRemotes()
    if CommF then
        local ok, res = pcall(function() return CommF:InvokeServer("getTradeInventory") end)
        if ok and type(res) == "table" and res.Items then
            myTradeItems = res.Items
        end
    end

    if #myTradeItems == 0 and CommF then
        local okInv, rawInv = pcall(function() return CommF:InvokeServer("getInventory") end)
        if okInv and type(rawInv) == "table" then
            for _, item in pairs(rawInv) do
                if type(item) == "table" and tostring(item.Type or "") == "Blox Fruit" then
                    table.insert(myTradeItems, {
                        ItemId = item.ItemId or item.Name,
                        Name   = item.Name,
                        Price  = item.Price or item.Value or 0,
                        Count  = item.Count or 1
                    })
                end
            end
        end
    end

    data.Inventories[LocalPlayer.Name] = { Items = myTradeItems, Heartbeat = os.time() }
    WriteJsonRoomFile(CFG.OrangeRoomsFile, data)

    local isHost = role:find("Host") ~= nil
    local partner = isHost and room.Clone or room.Host

    if isHost and not State.InitialServerChecked then
        State.InitialServerChecked = true
        local totalPlayers = #Players:GetPlayers()
        local partnerInServer = partner and Players:FindFirstChild(partner.Name) ~= nil
        if totalPlayers >= 12 and not partnerInServer then
            State.CurrentTask = string.format("%s Phòng %d: Full 12/12 mà %s chưa vào -> Hop low...", prefixTag, roomId, partner and partner.Name or "CloneTrade")
            HopLowPlayerServer()
            return
        end
    end

    if not isHost and room.Host and room.Host.JobId ~= "" and room.Host.JobId ~= tostring(game.JobId) then
        State.CurrentTask = string.format("%s Phòng %d: Teleport sang server Host (%s)...", prefixTag, roomId, room.Host.JobId:sub(1, 8))
        JoinServerByJobId(room.Host.JobId)
        return
    end

    local seatIndex = isHost and ((roomId - 1) * 2 + 1) or ((roomId - 1) * 2 + 2)
    local seatCF = TRADE_SEATS[seatIndex]
    if not seatCF then
        State.CurrentTask = "Hết ghế Mansion, đang chờ..."
        return
    end

    if hum.Sit and (hrp.Position - seatCF.Position).Magnitude > 8 then
        JumpOnceIfSittingForTween(hum, hrp, seatCF.Position, 5)
    end

    if not hum.Sit and (hrp.Position - seatCF.Position).Magnitude > 5 then
        State.AddedFruitIds = {}
        State.AddedFruitCount = 0
        State.HasAcceptedTrade = false
        State.WasSittingInTrade = false
        TweenTo(seatCF, true)
    end

    if not hum.Sit then
        State.AddedFruitIds = {}
        State.AddedFruitCount = 0
        State.HasAcceptedTrade = false
        State.WasSittingInTrade = false
        StopTween()
        hum.Jump = false
        State.IdleSeconds = 0
        local stab = hrp:FindFirstChild("__DojoFlightStabilizer")
        if stab then pcall(function() stab:Destroy() end) end
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        hrp.CFrame = seatCF
        local seatPart = workspace:FindPartOnRay(Ray.new(seatCF.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0)), char)
        if not (seatPart and seatPart:IsA("Seat")) then
            local okParts, nearParts = pcall(function()
                return workspace:GetPartBoundsInRadius(seatCF.Position, 6)
            end)
            if okParts and type(nearParts) == "table" then
                for _, obj in ipairs(nearParts) do
                    if obj:IsA("Seat") then
                        seatPart = obj
                        break
                    end
                end
            end
        end
        if seatPart and seatPart:IsA("Seat") then
            pcall(function() seatPart:Sit(hum) end)
        end
        task.wait(0.35)
        State.CurrentTask = string.format("%s: Đang ngồi vào ghế trade %d (%s)...", prefixTag, seatIndex, role)
        return
    end

    State.WasSittingInTrade = true

    -- Nếu đang Back-Help mà người được giúp đã hoàn thành Orange Belt trong file -> Nhảy khỏi ghế Trade ngay!
    if isBackHelp and ((room.Completed == true) or (helpeeName and data.CompletedUsers and data.CompletedUsers[helpeeName] ~= nil) or (partner == nil)) then
        State.CurrentTask = string.format("✅ %s: Acc Clone đã nhận thành công Orange Belt! Nhảy khỏi ghế Trade để tiếp tục...", prefixTag)
        ForceJumpOutSeat(hum)
        EnsureUnsitFromTradeSeat()
        State.HasAcceptedTrade = false
        State.WasSittingInTrade = false
        State.BackHelpMode = nil
        State.BackHelpTargetName = nil
        ClearMyBackHelpRoleInFile(CFG.OrangeRoomsFile)
        return
    end

    if State.HasAcceptedTrade then
        local elapsedSinceAccept = os.clock() - State.AcceptTradeTick
        if elapsedSinceAccept >= 15 then
            State.CurrentTask = "⚠️ Đã quá 15s sau khi Accept mà vẫn ngồi ghế (Trade Fail) -> Jump để thoát & thử lại!"
            ForceJumpOutSeat(hum)
            State.HasAcceptedTrade = false
            State.WasSittingInTrade = false
            State.AddedFruitIds = {}
            State.AddedFruitCount = 0
            task.wait(1.5)
        else
            State.CurrentTask = string.format("⏳ %s: Đã Accept Trade! Chờ bật khỏi ghế (%.1fs / 15s)...", prefixTag, elapsedSinceAccept)
        end
        return
    end

    State.CurrentTask = string.format("%s: Đang tại ghế trade %d (%s). Chờ partner...", prefixTag, seatIndex, role)
    local partnerPlayer = partner and Players:FindFirstChild(partner.Name)
    local partnerChar = partnerPlayer and partnerPlayer.Character
    local partnerHum = partnerChar and partnerChar:FindFirstChildOfClass("Humanoid")

    if partnerPlayer and partnerHum and partnerHum.Sit and data.Inventories[partner.Name] then
        local theirItems = data.Inventories[partner.Name].Items or {}
        local myFruitsToPut, _ = CalculateCrossInventoryTradePlan(myTradeItems, theirItems)

        RefreshRemotes()
        if myFruitsToPut and #myFruitsToPut >= 1 and TradeFunction then
            for _, fruitId in ipairs(myFruitsToPut) do
                local key = tostring(fruitId)
                if not State.AddedFruitIds[key] then
                    State.CurrentTask = string.format("%s (%s): Đang bỏ Fruit [%s] vào bàn...", prefixTag, role, key)
                    local okAdd = pcall(function()
                        TradeFunction:InvokeServer("addItem", fruitId, 1)
                    end)
                    if okAdd then
                        State.AddedFruitIds[key] = true
                        State.AddedFruitCount += 1
                    end
                    task.wait(0.4)
                end
            end

            if State.AddedFruitCount >= 1 and not State.HasAcceptedTrade then
                task.wait(1.2)
                State.CurrentTask = string.format("%s (%s): Đã bỏ %d Fruit -> Chạy Accept (duy nhất 1 lần)...", prefixTag, role, State.AddedFruitCount)
                State.HasAcceptedTrade = true
                State.AcceptTradeTick = os.clock()
                pcall(function()
                    local args = { "accept" }
                    game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("TradeFunction"):InvokeServer(unpack(args))
                end)
                task.wait(0.5)
                if HasRecentInternalTradeError() then
                    HandleOrangeInternalTradeError(isBackHelp, helpeeName)
                    return
                end
            end
        else
            State.CurrentTask = string.format("%s Phòng %d (%s): Chưa tìm thấy cặp Fruit không trùng chênh lệch <= 40%%!", prefixTag, roomId, role)
        end
    end
end

-- ==============================================================================
-- LOGIC BLUE BELT V6.2:
-- 1. TUYỆT ĐỐI KHÔNG RANDOM FRUIT NẾU CHƯA VÀO CHUNG SERVER
-- 2. KHI ĐÃ VÀO CHUNG SERVER: NẾU HOST ĐANG CD GACHA THÌ ĐỔI HOST <-> CLONE
--    (NẾU CẢ 2 ĐANG CD THÌ NGƯỜI ÍT THỜI GIAN CD HƠN LÀM HOST)
-- 3. HỖ TRỢ BACK-HELP BLUE BELT (KHÔNG CẦN REQUEST QUEST DOJO)
-- ==============================================================================
local function GetPhysicalFruitTools()
    local list = {}
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local nameLower = tool.Name:lower()
                    if tool:FindFirstChild("EatRemote", true) or tool.ToolTip == "Blox Fruit" or (nameLower:find("fruit") and not nameLower:find("belt")) then
                        table.insert(list, tool)
                    end
                end
            end
        end
    end
    return list
end

local function GetPhysicalFruitToolsCount()
    return #GetPhysicalFruitTools()
end

local function DropPhysicalFruitAndVerify()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum then return false end

    local toolsBefore = GetPhysicalFruitTools()
    local countBefore = #toolsBefore
    if countBefore == 0 then return false end

    local fruitTool = toolsBefore[1]
    local fruitName = fruitTool.Name

    if fruitTool.Parent ~= char then
        pcall(function() hum:EquipTool(fruitTool) end)
        task.wait(0.35)
    end

    local args = { "Drop" }
    pcall(function()
        local wsFruit = workspace:FindFirstChild(fruitName)
        local eatRem = (wsFruit and wsFruit:FindFirstChild("EatRemote", true)) or fruitTool:FindFirstChild("EatRemote", true)
        if eatRem then
            eatRem:InvokeServer(unpack(args))
        else
            workspace:WaitForChild(fruitName, 1):WaitForChild("EatRemote", 1):InvokeServer(unpack(args))
        end
    end)

    for _ = 1, 10 do
        task.wait(0.15)
        if GetPhysicalFruitToolsCount() < countBefore then
            return true
        end
    end
    return GetPhysicalFruitToolsCount() < countBefore
end

local function FindDroppedFruitNearMeetPos()
    local meetV3 = CFG.BlueBeltMeetPos.Position
    for _, obj in ipairs(workspace:GetChildren()) do
        if (obj:IsA("Tool") or obj:IsA("Model")) and not Players:GetPlayerFromCharacter(obj) then
            local nameLower = obj.Name:lower()
            if nameLower:find("fruit") or obj:FindFirstChild("EatRemote", true) or obj:FindFirstChild("Fruit") then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                if handle and (handle.Position - meetV3).Magnitude <= 45 then
                    return obj, handle
                end
            end
        end
    end
    return nil, nil
end

local function PickupDroppedFruitAndVerify(baselineCount)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end

    if GetPhysicalFruitToolsCount() > baselineCount then
        return true
    end

    local _, droppedHandle = FindDroppedFruitNearMeetPos()
    if not droppedHandle then
        return false
    end

    hrp.CFrame = droppedHandle.CFrame
    if typeof(firetouchinterest) == "function" then
        pcall(function()
            firetouchinterest(hrp, droppedHandle, 0)
            task.wait(0.05)
            firetouchinterest(hrp, droppedHandle, 1)
        end)
    end

    for _ = 1, 10 do
        task.wait(0.15)
        if GetPhysicalFruitToolsCount() > baselineCount then
            pcall(function() hum:UnequipTools() end)
            return true
        end
    end

    return GetPhysicalFruitToolsCount() > baselineCount
end

local function HandleBlueBeltWorkflow(isBackHelp, preloadedData, preloadedRoomId, preloadedRole, helpeeName)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    local prefixTag = isBackHelp and string.format("🤝 [BACK-HELP BLUE -> %s]", tostring(helpeeName or "Host")) or "Blue Belt"

    -- BƯỚC 1: Nhận & Claim quest tại Dojo Trainer trước (Bỏ qua nếu đang Back-Help)
    if not isBackHelp and not State.BlueQuestClaimed then
        State.CurrentTask = "Blue Belt: Bay đến Dojo Trainer nhận & claim quest..."
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            if res == "TIMEOUT" then return end
            if ok then
                State.BlueQuestClaimed = true
            end
        end
        return
    end

    -- BƯỚC 2: Đăng ký & đồng bộ phòng trong BlueSessionFile (Tuyệt đối chưa Random Fruit ở bước này)
    local data, roomId, role = preloadedData, preloadedRoomId, preloadedRole
    if not isBackHelp then
        data, roomId, role = RegisterAndSyncRoomRole(CFG.BlueSessionFile, "GetBlueBelt")
    end
    if not data or not roomId or not role then return end

    local room = data.Rooms[tostring(roomId)]
    if not room then return end

    local remCD, canRoll = CheckRandomFruitCooldown()
    local myBagFruitCount = GetPhysicalFruitToolsCount()

    room.Stage = tonumber(room.Stage) or 1
    if room.Host then
        room.Host.FruitCount = tonumber(room.Host.FruitCount) or 0
        if room.Host.Name == LocalPlayer.Name then
            room.Host.GachaCD = remCD
            room.Host.HasFruit = (myBagFruitCount > 0)
            room.Host.JobId = tostring(game.JobId)
            room.Host.Heartbeat = os.time()
        end
    end
    if room.Clone then
        room.Clone.FruitCount = tonumber(room.Clone.FruitCount) or 0
        if room.Clone.Name == LocalPlayer.Name then
            room.Clone.GachaCD = remCD
            room.Clone.HasFruit = (myBagFruitCount > 0)
            room.Clone.JobId = tostring(game.JobId)
            room.Clone.Heartbeat = os.time()
        end
    end
    WriteJsonRoomFile(CFG.BlueSessionFile, data)

    local isHost = (room.Host and room.Host.Name == LocalPlayer.Name) or false
    role = isHost and ("Host" .. roomId) or ("GetBlueBelt" .. roomId)
    State.BlueRoomId = roomId
    State.BlueRole = role
    local partner = isHost and room.Clone or room.Host

    -- Nếu chưa có Partner trong phòng -> Tuyệt đối không Random Fruit, đứng chờ ghép cặp
    if not partner then
        State.CurrentTask = string.format("%s (%s): Đang chờ Partner ghép cặp vào phòng %d (Chưa Random Fruit)...", prefixTag, role, roomId)
        return
    end

    -- Host kiểm tra server đầy 12/12 mà Partner chưa vào được
    if isHost and not State.BlueServerChecked then
        State.BlueServerChecked = true
        local totalPlayers = #Players:GetPlayers()
        local partnerInServer = Players:FindFirstChild(partner.Name) ~= nil
        if totalPlayers >= 12 and not partnerInServer then
            State.CurrentTask = string.format("%s Phòng %d: Server 12/12 mà %s chưa vào -> Hop low...", prefixTag, roomId, partner.Name)
            HopLowPlayerServer()
            return
        end
    end

    -- Clone nhảy sang server của Host
    if not isHost and room.Host and room.Host.JobId ~= "" and room.Host.JobId ~= tostring(game.JobId) then
        State.CurrentTask = string.format("%s (%s): Teleport sang server Host (%s)...", prefixTag, role, room.Host.JobId:sub(1, 8))
        JoinServerByJobId(room.Host.JobId)
        return
    end

    -- Kiểm tra đảm bảo CẢ HOST VÀ CLONE ĐÃ JOIN CHUNG SERVER
    local partnerPlayer = Players:FindFirstChild(partner.Name)
    local bothInSameServer = (partnerPlayer ~= nil)
        and (room.Host ~= nil and room.Clone ~= nil)
        and (tostring(room.Host.JobId) == tostring(game.JobId))
        and (tostring(room.Clone.JobId) == tostring(game.JobId))

    if not bothInSameServer then
        State.CurrentTask = string.format(
            "%s (%s): Đang đợi %s vào chung Server (Tuyệt đối không Random Fruit khi chưa chung Server)...",
            prefixTag, role, partner.Name
        )
        return
    end

    -- ==========================================================================
    -- BƯỚC 3: CẢ 2 ĐÃ CHUNG SERVER -> KIỂM TRA COOLDOWN GACHA ĐỂ ĐỔI HOST <-> CLONE
    -- Nếu Host đang CD Gacha thì chuyển Host -> Clone, Clone -> Host.
    -- Nếu cả 2 đang CD thì người ít thời gian CD hơn làm Host.
    -- ==========================================================================
    if room.Stage == 1 and not room.Drop1Done then
        local hostCD = tonumber(room.Host.GachaCD)
        local cloneCD = tonumber(room.Clone.GachaCD)

        if hostCD ~= nil and cloneCD ~= nil then
            if hostCD > 0 and cloneCD < hostCD then
                local oldHost = room.Host
                local oldClone = room.Clone
                room.Host = oldClone
                room.Clone = oldHost
                WriteJsonRoomFile(CFG.BlueSessionFile, data)

                isHost = (room.Host and room.Host.Name == LocalPlayer.Name) or false
                role = isHost and ("Host" .. roomId) or ("GetBlueBelt" .. roomId)
                State.BlueRole = role
                partner = isHost and room.Clone or room.Host
                State.CurrentTask = string.format(
                    "🔄 %s: Đã đổi vai trò Host <-> Clone do Gacha CD (Host mới: %s [%ds] | Clone mới: %s [%ds])!",
                    prefixTag, room.Host.Name, cloneCD, room.Clone.Name, hostCD
                )
                task.wait(0.3)
            end
        end
    end

    -- ==========================================================================
    -- BƯỚC 4: SAU KHI ĐÃ CHUNG SERVER & PHÂN ĐỊNH HOST/CLONE -> RANDOM FRUIT NẾU CẦN
    -- ==========================================================================
    myBagFruitCount = GetPhysicalFruitToolsCount()
    remCD, canRoll = CheckRandomFruitCooldown()
    local anyHasFruit = (myBagFruitCount > 0)
        or (room.Host and room.Host.HasFruit == true)
        or (room.Clone and room.Clone.HasFruit == true)

    -- Nếu chưa có Fruit trong balo và có thể Roll (đặc biệt là Host hoặc khi cả 2 chưa ai có Fruit) -> Roll ngay!
    if myBagFruitCount == 0 and canRoll and (isHost or not anyHasFruit) then
        RollRandomFruitNow()
        myBagFruitCount = GetPhysicalFruitToolsCount()
        remCD, canRoll = CheckRandomFruitCooldown()

        local freshData = ReadJsonRoomFile(CFG.BlueSessionFile)
        local freshRoom = freshData.Rooms[tostring(roomId)]
        if freshRoom then
            if freshRoom.Host and freshRoom.Host.Name == LocalPlayer.Name then
                freshRoom.Host.HasFruit = (myBagFruitCount > 0)
                freshRoom.Host.GachaCD = remCD
            elseif freshRoom.Clone and freshRoom.Clone.Name == LocalPlayer.Name then
                freshRoom.Clone.HasFruit = (myBagFruitCount > 0)
                freshRoom.Clone.GachaCD = remCD
            end
            WriteJsonRoomFile(CFG.BlueSessionFile, freshData)
            data = freshData
            room = freshRoom
        end
    end

    -- Kiểm tra Stage 5 (Đã hoàn thành đủ 2 lần nhặt Fruit cho cả Host & Clone)
    local hostCount = (room.Host and tonumber(room.Host.FruitCount)) or 0
    local cloneCount = (room.Clone and tonumber(room.Clone.FruitCount)) or 0

    if room.Stage >= 5 or (hostCount >= 2 and cloneCount >= 2) then
        if isBackHelp then
            State.CurrentTask = string.format(
                "🤝 %s (%s): Đã chuyền đủ Fruit 2 lần (Host=%d, Clone=%d)! Đang chờ %s Claim Blue Belt...",
                prefixTag, role, hostCount, cloneCount, tostring(helpeeName or partner.Name)
            )
            return
        end

        State.CurrentTask = string.format(
            "✅ Blue Belt (%s): Đã đảm bảo đủ Fruit 2 lần (Host=%d, Clone=%d)! Bay tới Dojo Trainer Claim Quest...",
            role, hostCount, cloneCount
        )
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            if res == "TIMEOUT" then return end
            task.wait(1.5)

            local beltStatus, _ = GetOwnedBelts()
            if not beltStatus["Blue"] then
                State.CurrentTask = "⚠️ Claim Quest nhưng chưa nhận được Blue Belt! Reset số lần Fruit về 0 và làm lại..."
                local freshData = ReadJsonRoomFile(CFG.BlueSessionFile)
                local freshRoom = freshData.Rooms[tostring(roomId)]
                if freshRoom then
                    if freshRoom.Host then freshRoom.Host.FruitCount = 0 end
                    if freshRoom.Clone then freshRoom.Clone.FruitCount = 0 end
                    freshRoom.Stage = 1
                    freshRoom.FirstDropper = nil
                    freshRoom.Drop1Done = false
                    freshRoom.Drop2Done = false
                    freshRoom.Drop3Done = false
                    freshRoom.Drop4Done = false
                    WriteJsonRoomFile(CFG.BlueSessionFile, freshData)
                end
                State.BlueBaselineCount = nil
                task.wait(1)
            else
                MarkMyBeltCompletedInFile(CFG.BlueSessionFile)
                State.CurrentTask = "🎉 Đã nhận thành công Blue Belt!"
            end
        end
        return
    end

    -- BƯỚC 5: Di chuyển tới điểm hẹn xung quanh 5848.94, 1208.31, 876.23
    local myStandCF = isHost and CFG.BlueBeltMeetPos or (CFG.BlueBeltMeetPos * CFrame.new(3.5, 0, 0))
    if (hrp.Position - CFG.BlueBeltMeetPos.Position).Magnitude > 15 then
        State.CurrentTask = string.format("%s (%s): Đang bay tới điểm hẹn (5848.94, 1208.31, 876.23)...", prefixTag, role)
        TweenTo(myStandCF, true)
        return
    end

    local partnerRoot = partnerPlayer and partnerPlayer.Character and partnerPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not (partnerRoot and (partnerRoot.Position - CFG.BlueBeltMeetPos.Position).Magnitude <= 35) then
        State.CurrentTask = string.format(
            "%s (%s) [Host:%d/2 | Clone:%d/2]: Đang chờ %s tới điểm hẹn...",
            prefixTag, role, hostCount, cloneCount, partner.Name
        )
        return
    end

    -- Nếu cả 2 đã ở điểm hẹn nhưng chưa ai có Fruit (cả 2 đều đang CD Gacha) -> Đợi người có CD thấp hơn (Host) hết CD để Roll
    local _, groundFruitCheck = FindDroppedFruitNearMeetPos()
    if room.Stage == 1 and not room.Drop1Done and not groundFruitCheck and myBagFruitCount == 0 and not (room.Host.HasFruit or room.Clone.HasFruit) then
        local hCD = tonumber(room.Host.GachaCD) or 0
        local cCD = tonumber(room.Clone.GachaCD) or 0
        State.CurrentTask = string.format(
            "⏳ %s (%s): Cả 2 đang Cooldown Gacha (Host %s: %ds | Clone %s: %ds) -> Đang chờ tại điểm hẹn...",
            prefixTag, role, room.Host.Name, hCD, room.Clone.Name, cCD
        )
        return
    end

    -- ==========================================================================
    -- BƯỚC 6: QUY TRÌNH CHUYỀN FRUIT 4 GIAI ĐOẠN LUÂN PHIÊN
    -- Tự động chọn người có Fruit ở Stage 1 làm FirstDropper (ưu tiên Host)
    -- ==========================================================================
    if room.Stage == 1 and not room.FirstDropper then
        if room.Host and room.Host.HasFruit then
            room.FirstDropper = "Host"
        elseif room.Clone and room.Clone.HasFruit then
            room.FirstDropper = "Clone"
        else
            room.FirstDropper = "Host"
        end
        WriteJsonRoomFile(CFG.BlueSessionFile, data)
    end

    local firstIsHost = (room.FirstDropper ~= "Clone")
    local stage = room.Stage

    -- Xác định ở Stage hiện tại ai là người Thả (Dropper) và ai là người Nhặt (Picker)
    local isMyTurnToDrop = false
    if stage == 1 or stage == 3 then
        isMyTurnToDrop = (isHost == firstIsHost)
    elseif stage == 2 or stage == 4 then
        isMyTurnToDrop = (isHost ~= firstIsHost)
    end

    local dropFlagKey = "Drop" .. tostring(stage) .. "Done"

    if isMyTurnToDrop then
        if GetPhysicalFruitToolsCount() == 0 and select(2, CheckRandomFruitCooldown()) then
            RollRandomFruitNow()
        end
        if not room[dropFlagKey] then
            State.CurrentTask = string.format("%s [Stage %d/4] (%s): Đang thả Fruit cho %s...", prefixTag, stage, role, partner.Name)
            hrp.CFrame = myStandCF
            if DropPhysicalFruitAndVerify() then
                local fresh = ReadJsonRoomFile(CFG.BlueSessionFile)
                local r = fresh.Rooms[tostring(roomId)]
                if r then
                    r[dropFlagKey] = true
                    WriteJsonRoomFile(CFG.BlueSessionFile, fresh)
                end
                State.BlueLastActionTick = os.clock()
            end
        else
            local _, handleOnGround = FindDroppedFruitNearMeetPos()
            if not handleOnGround and (os.clock() - State.BlueLastActionTick) > 12 and GetPhysicalFruitToolsCount() > 0 then
                room[dropFlagKey] = false
                WriteJsonRoomFile(CFG.BlueSessionFile, data)
            else
                State.CurrentTask = string.format("%s [Stage %d/4] (%s): Đã thả Fruit, chờ đảm bảo vào Balo %s...", prefixTag, stage, role, partner.Name)
            end
        end
    else
        if State.BlueBaselineCount == nil then
            State.BlueBaselineCount = GetPhysicalFruitToolsCount()
        end
        State.CurrentTask = string.format("%s [Stage %d/4] (%s): Đang nhặt & đảm bảo Fruit vào Balo...", prefixTag, stage, role)
        if PickupDroppedFruitAndVerify(State.BlueBaselineCount) then
            State.BlueBaselineCount = nil
            local fresh = ReadJsonRoomFile(CFG.BlueSessionFile)
            local r = fresh.Rooms[tostring(roomId)]
            if r then
                if isHost and r.Host then
                    r.Host.FruitCount = (tonumber(r.Host.FruitCount) or 0) + 1
                elseif not isHost and r.Clone then
                    r.Clone.FruitCount = (tonumber(r.Clone.FruitCount) or 0) + 1
                end
                r.Stage = stage + 1
                local nextDropKey = "Drop" .. tostring(stage + 1) .. "Done"
                r[nextDropKey] = false
                WriteJsonRoomFile(CFG.BlueSessionFile, fresh)
            end
            State.CurrentTask = string.format("✅ %s [Stage %d/4]: Đảm bảo Fruit đã vào Balo thành công!", prefixTag, stage)
        end
    end
end

-- ==============================================================================
-- REALKID BRIDGE V6.2 (CẬP NHẬT GREEN BELT SEA EVENTS CONFIG + DRACO / CHEST)
-- ==============================================================================
local function DisableRealKidRuntimeFlags()
    _G.Dojoo = false
    _G.AutoPrehistoricFully = false
    _G.IsAutoFarmingSeaEvent = false
    _G.SailBoats = false
end

local function SaveRealKidConfig(mode, beltName)
    EnsureDirectory("RealKidHub")
    EnsureDirectory("RealKidHub/save2")
    local content = SafeReadFile(CFG.RealKidConfigPath)
    local cfg = {}
    if content ~= "" then
        pcall(function() cfg = HttpService:JSONDecode(content) end)
    end

    local seaLevel = (beltName == "Yellow") and "Lv 1" or "Lv 5"
    cfg["ChooseSeaLevel"]              = seaLevel
    cfg["AutoEscapeRoughSea"]          = true
    cfg["AutoResetLostBoat"]           = true
    cfg["prehistoric_skull_guitar"]    = true
    cfg["attack_method_golem"]         = "Kill Aura"
    cfg["AutoFarmMaterialSkullGuitar"] = false
    cfg["AutoSkullGuitar"]             = false
    cfg["auto_load_script"]            = false

    -- CHỈ BẬT ResetVolcanoAfterCollectingLoot khi: Black Belt, Draco V1, Draco V3, hoặc Farm Bone/Egg V7 ("Prehistoric")
    local isBlackBelt = (beltName == "Black") or (mode == "Prehistoric")
    local isDracoV1   = (mode == "DragoV1")
    local isDracoV3   = (mode == "DragoV3")
    cfg["ResetVolcanoAfterCollectingLoot"] = (isBlackBelt or isDracoV1 or isDracoV3) and true or false

    -- Reset toàn bộ cờ nhiệm vụ (tắt auto_farm_general khi chạy các config khác)
    cfg["AutoDojoTrainer"]         = false
    cfg["AutoPrehistoricFully"]    = false
    cfg["AutoCraftVolcanicMagnet"] = false
    cfg["AutoDragoV1"]             = false
    cfg["AutoDragoV2"]             = false
    cfg["AutoDragoV3"]             = false
    cfg["AutoHopChest"]            = false
    cfg["Chest"]                   = false
    cfg["auto_farm_sea_event"]     = false
    cfg["AcceptRainbowQuest"]      = false
    cfg["AutoRainbowColors"]       = false
    cfg["auto_dragon_hunter"]      = false
    cfg["auto_farm_materials"]     = false
    cfg["auto_farm_general"]       = false
    cfg["weapon_choice"]           = "Melee"

    if mode == "Dojo" then
        cfg["AutoDojoTrainer"] = true
        if beltName == "Green" then
            cfg["selected_sea_events"] = GREEN_BELT_SEA_EVENTS
            cfg["auto_farm_sea_event"] = true
            _G.SelectedSeaEvents = GREEN_BELT_SEA_EVENTS
            _G.IsAutoFarmingSeaEvent = true
        else
            _G.IsAutoFarmingSeaEvent = false
        end
    elseif mode == "Prehistoric" then
        cfg["AutoPrehistoricFully"] = true
        cfg["ResetVolcanoAfterCollectingLoot"] = true
    elseif mode == "CraftVolcanicMagnet" then
        cfg["AutoCraftVolcanicMagnet"] = true
    elseif mode == "DragoV1" then
        cfg["AutoDragoV1"] = true
    elseif mode == "DragoV2" or mode == "FireFlower" then
        cfg["AutoDragoV2"] = true
    elseif mode == "DragoV3" then
        cfg["AutoDragoV3"] = true
    elseif mode == "HopChest" then
        cfg["AutoHopChest"]    = true
        cfg["Chest"]           = true
        cfg["MaxChestHop"]     = 30
        cfg["StopWhenChalice"] = false
    elseif mode == "Rainbow" or mode == "RainbowHaki" then
        cfg["weapon_choice"]      = "Melee"
        cfg["AcceptRainbowQuest"] = true
        cfg["AutoRainbowColors"]  = true
    
    -- [CẤU HÌNH MỚI CHO BIG UPDATE V7]
    elseif mode == "DragonHunter" then
        cfg["auto_dragon_hunter"] = true
    elseif mode == "FarmDragonScale" then
        cfg["auto_farm_materials"] = true
        cfg["material_choice"]     = "Dragon Scale"
    -- [CẤU HÌNH FARM BONES CHO 500 MASTERY DRAGON TALON]
    elseif mode == "FarmBones" or mode == "FarmDragonTalonMastery" then
        cfg["auto_farm_general"]    = true
        cfg["selected_farm_target"] = "Bones"
        cfg["weapon_choice"]        = "Melee"
    -- [CẤU HÌNH FARM MASTERY 500 SWORD (DRAGONHEART) & GUN (DRAGONSTORM) CHO V7]
    elseif mode == "FarmMasterySword" then
        cfg["auto_farm_general"]    = true
        cfg["selected_farm_target"] = "Bones"
        cfg["weapon_choice"]        = "Sword"
    elseif mode == "FarmMasteryGun" then
        cfg["auto_farm_general"]    = true
        cfg["selected_farm_target"] = "Bones"
        cfg["weapon_choice"]        = "Gun"
    end

    SafeWriteFile(CFG.RealKidConfigPath, HttpService:JSONEncode(cfg))
    State.RealKidMode = mode
    State.RealKidBelt = beltName
    State.RealKidSeaLevel = seaLevel
end

local function StartRealKidMain()
    if State.RealKidStarted then
        SetupRealKidPortalHook()
        return
    end
    State.RealKidStarted = true

    task.spawn(function()
        getgenv().Key = CFG.RealKidKey
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/main.lua"))()
        end)
    end)

    task.spawn(function()
        for _ = 1, 60 do
            SetupRealKidPortalHook()
            if State.RealKidTpHooked then break end
            task.wait(0.5)
        end
    end)
end

local function TweenToPosition(targetPos)
    if typeof(TweenTo) == "function" then
        return TweenTo(targetPos, true)
    end
    return false
end

local function DirectTween(targetCF)
    if typeof(TweenTo) == "function" then
        return TweenTo(targetCF, true)
    end
    return false
end

StartRealKidWithMode = function(mode, beltName)
    local targetSeaLevel = (beltName == "Yellow") and "Lv 1" or "Lv 5"
    local isConfigChanged = (State.RealKidMode ~= mode) or (State.RealKidBelt ~= beltName) or (State.RealKidSeaLevel ~= targetSeaLevel)
    if isConfigChanged then
        SaveRealKidConfig(mode, beltName)
    end
    -- Nếu RealKid đang chạy ở mode/belt khác hoặc đang chạy RealKidHop/script custom Timeout -> Phải Hop Low để refresh RealKid
    if State.RealKidHopStarted or State.CustomTimeoutScriptLoaded or (State.RealKidStarted and isConfigChanged) then
        StopTween()
        DisableRealKidRuntimeFlags()
        State.CurrentTask = string.format(
            "🔄 [REFRESH REALKID]: Chuyển mode RealKid sang [%s%s] -> Đang Hop Low để refresh RealKid...",
            tostring(mode), beltName and (" - " .. tostring(beltName)) or ""
        )
        HopLowPlayerServer()
        task.wait(3)
        return
    end
    if State.RealKidStarted then
        return
    end
    State.RealKidStarted = true

    task.spawn(function()
        getgenv().Key = CFG.RealKidKey
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/main.lua"))()
        end)
    end)

    task.spawn(function()
        for _ = 1, 60 do
            SetupRealKidPortalHook()
            if State.RealKidTpHooked then break end
            task.wait(0.5)
        end
    end)
end

task.spawn(function()
    while State.Running do
        if State.IsKeyValid and State.RealKidStarted and CommF then
            pcall(function()
                CommF:InvokeServer("BuyBoat", "Guardian")
            end)
        end
        task.wait(30)
    end
end)

-- ==============================================================================
-- LOGIC BLACK BELT: NHẬN QUEST DOJO TRƯỚC -> CHẠY REALKID PREHISTORIC -> +3 BONES HOP
-- ==============================================================================
local function HandleBlackBeltWorkflow()
    if not State.BlackQuestClaimed then
        if not EnsureRealKidInactiveBeforeTween("Nhận Quest Black Belt") then
            return
        end
        State.CurrentTask = "Black Belt: Bay tới Dojo Trainer nhận & claim quest trước khi bật RealKid Prehistoric..."
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            if res == "TIMEOUT" then return end
            if ok then
                State.InitialDinoBones = GetMaterialCount("Dinosaur Bones")
                State.CurrentDinoBones = State.InitialDinoBones
                State.BlackQuestClaimed = true
            end
        end
        return
    end

    local currentBones = GetMaterialCount("Dinosaur Bones")
    State.CurrentDinoBones = currentBones
    if State.InitialDinoBones == nil then
        State.InitialDinoBones = currentBones
    end

    local gainedBones = currentBones - State.InitialDinoBones
    if gainedBones >= 3 then
        State.CurrentTask = string.format(
            "🎉 Black Belt: Dinosaur Bones đã tăng +%d (từ %d -> %d)! Đang Hop Low để refresh RealKid...",
            gainedBones, State.InitialDinoBones, currentBones
        )
        HopLowPlayerServer()
        task.wait(3)
        return
    end

    State.CurrentTask = string.format(
        "🌋 Black Belt: Đã nhận Quest Dojo! Đang chạy RealKid [AutoPrehistoricFully] | Bones: %d (+%d/3)...",
        currentBones, math.max(0, gainedBones)
    )
    StartRealKidWithMode("Prehistoric", "Black")
end

-- ==============================================================================
-- LOGIC CÁC BELT REALKID SUPPORT (WHITE, YELLOW, GREEN, PURPLE, RED)
-- BẮT BUỘC NHẬN QUEST DOJO TRƯỚC & KHÔNG BỊ TIMEOUT MỚI CHẠY REALKID
-- ==============================================================================
local function HandleSupportedBeltWorkflow(beltName)
    if not State.SupportedBeltQuestClaimed[beltName] then
        if not EnsureRealKidInactiveBeforeTween("Nhận Quest " .. tostring(beltName) .. " Belt") then
            return
        end
        State.CurrentTask = string.format("%s Belt: Bay tới Dojo Trainer nhận & claim quest trước khi chạy RealKid...", beltName)
        if TweenTo(CFG.DojoTrainerPos, true) then
            local ok, res = InteractDojoTrainerQuest()
            if res == "TIMEOUT" then return end
            if ok then
                State.SupportedBeltQuestClaimed[beltName] = true
            end
        end
        return
    end

    local seaLvlText = (beltName == "Yellow") and "Lv 1" or "Lv 5"
    local extraInfo = (beltName == "Green") and " | AutoSeaEvent + Sit Full Noclip ON" or ""
    State.CurrentTask = string.format(
        "🥋 Đang làm đai %s (Đã nhận Quest Dojo | RealKid AutoDojoTrainer | Sea: %s%s)...",
        beltName, seaLvlText, extraInfo
    )
    StartRealKidWithMode("Dojo", beltName)
end

-- ==============================================================================
-- CƠ CHẾ AUTO DRACO SAU KHI HOÀN THÀNH 8 ĐAI (TETHER -> V1 -> V2 -> V3 + CHEST HOP)
-- ==============================================================================
local function ReadTetherLearnedFile()
    EnsureDirectory(CFG.FolderName)
    local raw = SafeReadFile(CFG.TetherLearnedFile)
    if raw ~= "" then
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(data) == "table" then
            return data
        end
    end
    return {}
end

local function IsTetherLearnedSaved()
    local data = ReadTetherLearnedFile()
    return data[LocalPlayer.Name] == true
end

local function MarkTetherLearnedSaved()
    EnsureDirectory(CFG.FolderName)
    local data = ReadTetherLearnedFile()
    data[LocalPlayer.Name] = true
    SafeWriteFile(CFG.TetherLearnedFile, HttpService:JSONEncode(data))
    State.TetherLearned = true
end

local function SpeakDragonWizard()
    RefreshRemotes()
    local rf = InteractDragonQuest
    if not rf then
        local modules = ReplicatedStorage:WaitForChild("Modules", 3)
        local net = modules and modules:WaitForChild("Net", 3)
        rf = net and net:WaitForChild("RF/InteractDragonQuest", 3)
        InteractDragonQuest = rf
    end
    if not rf then return nil end

    local ok, result = pcall(function()
        return rf:InvokeServer({
            NPC = "Dragon Wizard",
            Command = "Speak"
        })
    end)

    if ok and type(result) == "table" then
                State.LastWizardResult = result
        return result
    end
    return nil
end

-- // CẬP NHẬT REMOTE LEARN TETHER TẠI ĐÂY KHI CẦN
-- // REMOTE MUA / ĐỔI RACE DRACO (DRAGON WIZARD - DRAGONRACE)
local function BuyDracoRaceRemote()
    RefreshRemotes()
    if not InteractDragonQuest then
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        InteractDragonQuest = net and net:FindFirstChild("RF/InteractDragonQuest")
    end
    if not InteractDragonQuest then return false end
    local args = {
        {
            NPC = "Dragon Wizard",
            Command = "DragonRace"
        }
    }
    local ok, res = pcall(function()
        return InteractDragonQuest:InvokeServer(unpack(args))
    end)
    return ok, res
end

local function ExecuteLearnTetherRemote()
    RefreshRemotes()
    if not InteractDragonQuest then return false end
    local ok = pcall(function()
        InteractDragonQuest:InvokeServer({
            NPC = "Dragon Wizard",
            Command = "LearnTether" -- Sẽ cập nhật remote LearnTether chính xác sau
        })
    end)
    return ok
end

-- ==============================================================================
-- HỆ THỐNG ĐỌC CHUẨN XÁC BELI, FRAGMENTS, STAT POINTS, 5 STATS & RACE TỪ LOCALPLAYER.DATA
-- ==============================================================================
local function GetStatValue(statsFolder, name)
    if not statsFolder then return 0 end
    local item = statsFolder:FindFirstChild(name)
    if item then
        if item:IsA("ValueBase") then return tonumber(item.Value) or 0 end
        local lvl = item:FindFirstChild("Level")
        if lvl and lvl:IsA("ValueBase") then return tonumber(lvl.Value) or 0 end
    end
    return 0
end

local function GetPlayerStatsSummary()
    local summary = {
        Race      = "Unknown",
        Beli      = 0,
        Fragments = 0,
        Points    = 0,
        Melee     = 0,
        Defense   = 0,
        Sword     = 0,
        Gun       = 0,
        Fruit     = 0
    }
    local data = LocalPlayer:FindFirstChild("Data")
    if data then
        summary.Race      = (data:FindFirstChild("Race") and tostring(data.Race.Value)) or "Unknown"
        summary.Beli      = (data:FindFirstChild("Beli") and tonumber(data.Beli.Value)) or 0
        summary.Fragments = (data:FindFirstChild("Fragments") and tonumber(data.Fragments.Value)) or 0
        summary.Points    = (data:FindFirstChild("Points") and tonumber(data.Points.Value)) or 0

        local statsFolder = data:FindFirstChild("Stats")
        if statsFolder then
            summary.Melee   = GetStatValue(statsFolder, "Melee")
            summary.Defense = GetStatValue(statsFolder, "Defense")
            summary.Sword   = GetStatValue(statsFolder, "Sword")
            summary.Gun     = GetStatValue(statsFolder, "Gun")
            local fruitVal  = GetStatValue(statsFolder, "Demon Fruit")
            if fruitVal == 0 then
                fruitVal = GetStatValue(statsFolder, "Blox Fruit")
            end
            summary.Fruit = fruitVal
        end
    end
    if summary.Race == "Unknown" and State.LastWizardResult and type(State.LastWizardResult.Race) == "string" then
        summary.Race = State.LastWizardResult.Race
    end
    return summary
end

local function GetCurrentPlayerRace()
    local data = LocalPlayer:FindFirstChild("Data")
    local raceVal = data and data:FindFirstChild("Race")
    if raceVal and type(raceVal.Value) == "string" and raceVal.Value ~= "" then
        return raceVal.Value
    end
    if State.LastWizardResult and type(State.LastWizardResult.Race) == "string" then
        return State.LastWizardResult.Race
    end
    return ""
end

local function GetCurrentPlayerBeli()
    local data = LocalPlayer:FindFirstChild("Data")
    if data and data:FindFirstChild("Beli") then
        local val = tonumber(data.Beli.Value)
        if val and val > 0 then return val end
    end
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls and ls:FindFirstChild("Beli") then
        return tonumber(ls.Beli.Value) or 0
    end
    return (data and data:FindFirstChild("Beli") and tonumber(data.Beli.Value)) or 0
end

local function GetCurrentPlayerFragments()
    local data = LocalPlayer:FindFirstChild("Data")
    return (data and data:FindFirstChild("Fragments") and tonumber(data.Fragments.Value)) or 0
end

local function GetCurrentPlayerStatPoints()
    local data = LocalPlayer:FindFirstChild("Data")
    return (data and data:FindFirstChild("Points") and tonumber(data.Points.Value)) or 0
end

-- ==============================================================================
-- KIỂM TRA RAINBOW HAKI (RAINBOW SAVIOUR) TỪ TÚI ĐỒ (ITEMREPLICATION)
-- ==============================================================================
local function CheckRainbowSaviour()
    if State.HasRainbowHaki then
        return true, 1
    end
    local _, hasRainbow = ScanInventoryForSpecialItems()
    if hasRainbow then
        State.HasRainbowHaki = true
        return true, 1
    end
    return false, 0
end

-- ==============================================================================
-- KIỂM TRA DRACO V2 THÔNG QUA REMOTE DRAGON WIZARD (COMMAND = "SPEAK")
-- NẾU AvailableVQuest CHỨA "V3" (V3, V3canstart, V3InProgress) -> ĐÃ V2
-- NẾU AvailableVQuest CHỨA "V2" (V2InProgress) -> MỚI V1
-- ==============================================================================
-- // =========================================================================
-- // HELPER FUNCTIONS FOR RACE & BELI (SCOPED BEFORE CHECKHASDRACOV2)
-- // =========================================================================
-- [ĐÃ XÓA HÀM TRÙNG LẶP ĐỌC SAI REPLICATEDSTORAGE.DATA]

local function SpeakDragonWizard()
    local rf = ReplicatedStorage:WaitForChild("Modules", 5)
        and ReplicatedStorage.Modules:WaitForChild("Net", 5)
        and ReplicatedStorage.Modules.Net:WaitForChild("RF/InteractDragonQuest", 5)
    if not rf then return nil end
    local args = {
        {
            NPC = "Dragon Wizard",
            Command = "Speak"
        }
    }
    local success, res = pcall(function()
        return rf:InvokeServer(unpack(args))
    end)
    if success and typeof(res) == "table" then
        return res
    end
    return nil
end

-- 1. CẬP NHẬT CHECK DRACO V3: Kiểm tra "Primordial Reign" trong Backpack / Character
-- [REPLACED CheckHasDracoV3]


-- 2. FIX CHECK DRACO V2: Bắt buộc đến tận nơi (<= 25 studs) và nhận được phản hồi từ Dragon Wizard mới khóa cờ CheckedOnce
-- [REPLACED CheckHasDracoV2]


-- // =========================================================================
-- // [BIG UPDATE V7] WORKFLOW DRAGONHEART & DRAGONSTORM (UI V7 & AUTO FARM/CRAFT)
-- // =========================================================================
local V7Labels = {}

local function SwitchToV7CraftingUI()
    if State.V7UISwitched then return end
    State.V7UISwitched = true

    -- Xóa toàn bộ các phần tử UI V6.2 cũ bên trong MainFrame (trừ UICorner, UIStroke và UnloadBtn)
    for _, child in ipairs(MainFrame:GetChildren()) do
        if not child:IsA("UICorner") and not child:IsA("UIStroke") and child ~= UnloadBtn then
            pcall(function() child:Destroy() end)
        end
    end

    MainFrame.Size = UDim2.new(0, 380, 0, 360)
    UIStroke.Color = Color3.fromRGB(255, 85, 45)

    local function MakeV7Label(yPos, text, color, isBold, size)
        local lbl = Instance.new("TextLabel", MainFrame)
        lbl.Size = UDim2.new(1, -24, 0, 22)
        lbl.Position = UDim2.new(0, 12, 0, yPos)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = color or Color3.fromRGB(255, 255, 255)
        lbl.Font = isBold and Enum.Font.GothamBold or Enum.Font.GothamSemibold
        lbl.TextSize = size or 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        return lbl
    end

    V7Labels.Title       = MakeV7Label(10, "🐉 BIG UPDATE V7 // DRAGONHEART & DRAGONSTORM", Color3.fromRGB(255, 110, 50), true, 13)
    V7Labels.PingServer  = MakeV7Label(34, "⚡ Ping: 0 ms | 🕒 Hop CD: --", Color3.fromRGB(130, 230, 255), false, 12)
    V7Labels.Dragonheart = MakeV7Label(62, "🗡️ Dragonheart: Đang kiểm tra...", Color3.fromRGB(255, 215, 0), true, 12)
    V7Labels.Dragonstorm = MakeV7Label(86, "🔫 Dragonstorm: Đang kiểm tra...", Color3.fromRGB(255, 215, 0), true, 12)

    local matBox = Instance.new("Frame", MainFrame)
    matBox.Size = UDim2.new(1, -24, 0, 110)
    matBox.Position = UDim2.new(0, 12, 0, 114)
    matBox.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
    Instance.new("UICorner", matBox).CornerRadius = UDim.new(0, 6)

    local function MakeMatRow(yOffset, text)
        local l = Instance.new("TextLabel", matBox)
        l.Size = UDim2.new(1, -16, 0, 22)
        l.Position = UDim2.new(0, 8, 0, yOffset)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamSemibold
        l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextColor3 = Color3.fromRGB(220, 220, 220)
        l.Text = text
        return l
    end

    V7Labels.MatEgg   = MakeMatRow(6,  "🥚 Dragon Egg: 0/3")
    V7Labels.MatBones = MakeMatRow(31, "🦴 Dinosaur Bones: 0/16")
    V7Labels.MatEmber = MakeMatRow(56, "🔥 Blaze Ember: 0/45")
    V7Labels.MatScale = MakeMatRow(81, "🟢 Dragon Scale: 0/5")

    V7Labels.Task = Instance.new("TextLabel", MainFrame)
    V7Labels.Task.Size = UDim2.new(1, -24, 0, 72)
    V7Labels.Task.Position = UDim2.new(0, 12, 0, 234)
    V7Labels.Task.BackgroundTransparency = 1
    V7Labels.Task.Font = Enum.Font.GothamBold
    V7Labels.Task.TextSize = 12
    V7Labels.Task.TextWrapped = true
    V7Labels.Task.TextXAlignment = Enum.TextXAlignment.Left
    V7Labels.Task.TextYAlignment = Enum.TextYAlignment.Top
    V7Labels.Task.TextColor3 = Color3.fromRGB(120, 255, 160)
    V7Labels.Task.Text = "Đang đồng bộ nguyên liệu V7..."
end

local function UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
    if not State.V7UISwitched then return end
    local srvElapsed = os.clock() - (State.ServerJoinClock or os.clock())
    local srvRemain = math.max(0, math.floor((CFG.MaxServerStaySec or 7200) - srvElapsed))
    local shHours = math.floor(srvRemain / 3600)
    local shMins  = math.floor((srvRemain % 3600) / 60)
    local shSecs  = srvRemain % 60
    V7Labels.PingServer.Text = string.format(
        "⚡ Ping: %d ms | ⏳ Idle: %.0fs | 🕒 Hop CD (2h): %02d:%02d:%02d",
        State.CurrentPing or 0, State.IdleSeconds or 0, shHours, shMins, shSecs
    )

    V7Labels.Dragonheart.Text = State.HasDragonheart and "🗡️ Dragonheart: ✅ [ĐÃ SỞ HỮU]" or "🗡️ Dragonheart: ❌ [CHƯA CÓ] (1 Egg | 6 Bones | 15 Ember)"
    V7Labels.Dragonheart.TextColor3 = State.HasDragonheart and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 200, 80)

    V7Labels.Dragonstorm.Text = State.HasDragonstorm and "🔫 Dragonstorm: ✅ [ĐÃ SỞ HỮU]" or "🔫 Dragonstorm: ❌ [CHƯA CÓ] (2 Egg | 10 Bones | 5 Scale | 30 Ember)"
    V7Labels.Dragonstorm.TextColor3 = State.HasDragonstorm and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 200, 80)

    local curEgg   = State.CurrentDragonEgg or 0
    local curBones = State.CurrentDinoBones or 0
    local curEmber = State.CurrentBlazeEmber or 0
    local curScale = State.CurrentDragonScale or 0

    V7Labels.MatEgg.Text   = string.format("🥚 Dragon Egg: %d / %d %s", curEgg, reqEgg, curEgg >= reqEgg and "✅" or "⏳")
    V7Labels.MatEgg.TextColor3 = (curEgg >= reqEgg) and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 150, 100)

    V7Labels.MatBones.Text = string.format("🦴 Dinosaur Bones: %d / %d %s", curBones, reqBones, curBones >= reqBones and "✅" or "⏳")
    V7Labels.MatBones.TextColor3 = (curBones >= reqBones) and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 150, 100)

    V7Labels.MatEmber.Text = string.format("🔥 Blaze Ember: %d / %d %s", curEmber, reqEmber, curEmber >= reqEmber and "✅" or "⏳")
    V7Labels.MatEmber.TextColor3 = (curEmber >= reqEmber) and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 150, 100)

    V7Labels.MatScale.Text = string.format("🟢 Dragon Scale: %d / %d %s", curScale, reqScale, curScale >= reqScale and "✅" or "⏳")
    V7Labels.MatScale.TextColor3 = (curScale >= reqScale) and Color3.fromRGB(100, 255, 130) or Color3.fromRGB(255, 150, 100)

    V7Labels.Task.Text = "Trạng thái: " .. tostring(State.CurrentTask)
end

-- Hàm lấy Mastery của vũ khí (Dragonheart / Dragonstorm) và tự động LoadItem nếu cần
local function GetWeaponMasteryAndEnsureLoaded(weaponName)
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            local tool = container:FindFirstChild(weaponName)
            if tool and tool:IsA("Tool") then
                local lvl = tool:FindFirstChild("Level")
                if lvl then
                    local mas = tonumber(lvl.Value) or 0
                    if weaponName == "Dragonheart" then State.DragonheartMastery = mas end
                    if weaponName == "Dragonstorm" then State.DragonstormMastery = mas end
                    return mas, true
                end
            end
        end
    end

    -- Nếu chưa trang bị ra Backpack, gọi LoadItem (giãn cách 4s để tránh spam remote)
    if CommF and (os.clock() - (State.LastLoadWeaponTick or 0)) >= 4.0 then
        State.LastLoadWeaponTick = os.clock()
        pcall(function() CommF:InvokeServer("LoadItem", weaponName) end)
        task.wait(0.35)
        for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
            if container then
                local tool = container:FindFirstChild(weaponName)
                if tool and tool:IsA("Tool") and tool:FindFirstChild("Level") then
                    local mas = tonumber(tool.Level.Value) or 0
                    if weaponName == "Dragonheart" then State.DragonheartMastery = mas end
                    if weaponName == "Dragonstorm" then State.DragonstormMastery = mas end
                    return mas, true
                end
            end
        end
    end

    if weaponName == "Dragonheart" then return State.DragonheartMastery or 0, false end
    if weaponName == "Dragonstorm" then return State.DragonstormMastery or 0, false end
    return 0, false
end

-- Hàm kiểm tra Stat hiện tại, tự động Reset Stat nếu thiếu và nâng 2800 vào targetStat ("Sword" hoặc "Gun"), còn lại chia đều Melee & Defense
local function EnsureV7WeaponStatAllocation(targetStat, requiredStatVal)
    requiredStatVal = requiredStatVal or 2800
    local stats = GetPlayerStatsSummary()
    local curVal = stats[targetStat] or 0

    -- Nếu chỉ số mục tiêu đã >= 2800 và không còn điểm dư đáng kể thì hoàn tất
    if curVal >= requiredStatVal and (stats.Points or 0) < 2 then
        return true
    end

    RefreshRemotes()
    if not CommF then return false end

    -- Nếu điểm hiện tại + điểm chưa cộng < 2800 -> Thực hiện Reset Stat
    if (curVal + (stats.Points or 0)) < requiredStatVal then
        State.CurrentTask = string.format("🔄 [V7 STAT] Chỉ số %s (%d) < %d -> Đang Reset Stat...", targetStat, curVal, requiredStatVal)
        pcall(function() CommF:InvokeServer("BlackbeardReward", "Refund", "1") end)
        task.wait(0.25)
        pcall(function() CommF:InvokeServer("BlackbeardReward", "Refund", "2") end)
        task.wait(0.25)
        pcall(function() CommF:InvokeServer("RedeemFreeStats") end)
        task.wait(0.5)
        stats = GetPlayerStatsSummary()
        curVal = stats[targetStat] or 0
    end

    -- 1. Cộng điểm vào targetStat ("Sword" hoặc "Gun") cho đủ 2800
    local needAdd = math.max(0, requiredStatVal - curVal)
    if needAdd > 0 and (stats.Points or 0) > 0 then
        local addAmt = math.min(needAdd, stats.Points)
        State.CurrentTask = string.format("➕ [V7 STAT] Đang nâng %s thêm +%d điểm (Mục tiêu: %d)...", targetStat, addAmt, requiredStatVal)
        pcall(function()
            local args = { "AddPoint", targetStat, addAmt }
            game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
        end)
        task.wait(0.35)
    end

    -- 2. Chia đều toàn bộ điểm Stat Point còn lại cho Melee và Defense
    stats = GetPlayerStatsSummary()
    local remainPoints = stats.Points or 0
    if remainPoints > 0 then
        local halfPts = math.floor(remainPoints / 2)
        local defPts  = remainPoints - halfPts
        if halfPts > 0 then
            pcall(function()
                local args = { "AddPoint", "Melee", halfPts }
                game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
            end)
            task.wait(0.25)
        end
        if defPts > 0 then
            pcall(function()
                local args = { "AddPoint", "Defense", defPts }
                game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
            end)
            task.wait(0.25)
        end
    end

    return true
end

-- Hàm Craft tại Dragon Hunter NPC
local function ExecuteCraftDragonWeapons()
    -- Sẵn sàng nhận Remote Craft của bạn khi có
end

local function HandleV7DragonWeaponsWorkflow()
    SwitchToV7CraftingUI()

    -- Kiểm tra Hop 2h (7200s) cho chế độ V7
    local srvElapsed = os.clock() - (State.ServerJoinClock or os.clock())
    if srvElapsed >= (CFG.MaxServerStaySec or 7200) then
        State.CurrentTask = "🕒 [V7] Đã ở trong Server đủ 2 tiếng (7200s) -> Đang Hop Low Server..."
        UpdateV7UI(0, 0, 0, 0)
        HopLowPlayerServer()
        task.wait(3)
        return
    end

    -- Tính tổng nguyên liệu cần cho cả 2 món (trừ đi món nào đã sở hữu)
    local needHeart = not State.HasDragonheart
    local needStorm = not State.HasDragonstorm

    local reqEgg   = (needHeart and 1 or 0) + (needStorm and 2 or 0)
    local reqBones = (needHeart and 6 or 0) + (needStorm and 10 or 0)
    local reqEmber = (needHeart and 15 or 0) + (needStorm and 30 or 0)
    local reqScale = (needStorm and 5 or 0)

    local curEgg   = State.CurrentDragonEgg or 0
    local curBones = State.CurrentDinoBones or 0
    local curEmber = State.CurrentBlazeEmber or 0
    local curScale = State.CurrentDragonScale or 0

    UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)

    -- =========================================================================
    -- KHI ĐÃ SỞ HỮU CẢ 2 VŨ KHÍ (DRAGONHEART & DRAGONSTORM):
    -- FARM 500 MASTERY CHO SWORD TRƯỚC -> GUN SAU -> HOÀN TẤT NÂNG LẠI SWORD 2800
    -- =========================================================================
    if not needHeart and not needStorm then
        local swordMas = GetWeaponMasteryAndEnsureLoaded("Dragonheart")
        local gunMas   = GetWeaponMasteryAndEnsureLoaded("Dragonstorm")

        if V7Labels and V7Labels.Dragonheart then
            V7Labels.Dragonheart.Text = string.format("🗡️ Dragonheart: ✅ [ĐÃ CÓ | Mastery: %d/500]", swordMas)
        end
        if V7Labels and V7Labels.Dragonstorm then
            V7Labels.Dragonstorm.Text = string.format("🔫 Dragonstorm: ✅ [ĐÃ CÓ | Mastery: %d/500]", gunMas)
        end

        -- 1. FARM MASTERY 500 CHO SWORD (DRAGONHEART) TRƯỚC
        if swordMas < 500 then
            if State.RealKidStarted and State.V7ActiveFarmStep and State.V7ActiveFarmStep ~= "FarmMasterySword" then
                State.CurrentTask = "🔄 Đang Hop Low để chuyển sang chế độ Farm 500 Mastery Sword (Dragonheart)..."
                UpdateV7UI(0, 0, 0, 0)
                HopLowPlayerServer()
                task.wait(3)
                return
            end

            EnsureV7WeaponStatAllocation("Sword", 2800)
            State.V7ActiveFarmStep = "FarmMasterySword"
            State.FarmingDragonTalonMastery = true
            local stats = GetPlayerStatsSummary()
            State.CurrentTask = string.format(
                "🗡️ [V7 MASTERY SWORD] Dragonheart: %d/500 | Stat Sword: %d (Melee: %d, Def: %d) -> RealKid Farm Bones (Sword)...",
                swordMas, stats.Sword, stats.Melee, stats.Defense
            )
            UpdateV7UI(0, 0, 0, 0)
            StartRealKidWithMode("FarmMasterySword")
            return
        end

        -- 2. SAU KHI SWORD ĐỦ 500 MASTERY -> FARM MASTERY 500 CHO GUN (DRAGONSTORM)
        if gunMas < 500 then
            if State.RealKidStarted and State.V7ActiveFarmStep and State.V7ActiveFarmStep ~= "FarmMasteryGun" then
                State.CurrentTask = "🎉 Dragonheart đã đạt 500 Mastery! Đang Hop Low để chuyển sang Farm 500 Mastery Gun (Dragonstorm)..."
                UpdateV7UI(0, 0, 0, 0)
                HopLowPlayerServer()
                task.wait(3)
                return
            end

            EnsureV7WeaponStatAllocation("Gun", 2800)
            State.V7ActiveFarmStep = "FarmMasteryGun"
            State.FarmingDragonTalonMastery = true
            local stats = GetPlayerStatsSummary()
            State.CurrentTask = string.format(
                "🔫 [V7 MASTERY GUN] Dragonstorm: %d/500 | Stat Gun: %d (Melee: %d, Def: %d) -> RealKid Farm Bones (Gun)...",
                gunMas, stats.Gun, stats.Melee, stats.Defense
            )
            UpdateV7UI(0, 0, 0, 0)
            StartRealKidWithMode("FarmMasteryGun")
            return
        end

        -- 3. CẢ SWORD VÀ GUN ĐỀU ĐÃ ĐỦ 500 MASTERY -> RESET & NÂNG LẠI STAT SWORD 2800, CHIA ĐỀU MELEE & DEFENSE
        State.FarmingDragonTalonMastery = false
        if State.RealKidStarted and (State.V7ActiveFarmStep == "FarmMasterySword" or State.V7ActiveFarmStep == "FarmMasteryGun") then
            EnsureV7WeaponStatAllocation("Sword", 2800)
            State.V7ActiveFarmStep = "CompletedV7"
            State.CurrentTask = "🏆 Cả Dragonheart & Dragonstorm đã đạt 500 Mastery! Đang Hop Low để hoàn tất..."
            UpdateV7UI(0, 0, 0, 0)
            HopLowPlayerServer()
            task.wait(3)
            return
        end

        EnsureV7WeaponStatAllocation("Sword", 2800)
        State.CurrentTask = string.format(
            "🏆 HOÀN TẤT V7: Đã sở hữu & Max 500 Mastery cả Dragonheart (%d) và Dragonstorm (%d)!",
            swordMas, gunMas
        )
        UpdateV7UI(0, 0, 0, 0)
        return
    end

    -- ƯU TIÊN 1: Thiếu Dinosaur Bones hoặc Dragon Egg -> Chạy PrehistoricFully + ResetVolcanoAfterCollectingLoot
    if curBones < reqBones or curEgg < reqEgg then
        if State.RealKidStarted and State.V7ActiveFarmStep and State.V7ActiveFarmStep ~= "Prehistoric" then
            State.CurrentTask = "🔄 Đang Hop Low để chuyển Mode sang Prehistoric..."
            HopLowPlayerServer()
            task.wait(3)
            return
        end
        State.V7ActiveFarmStep = "Prehistoric"
        State.ActiveHistoricMode = "DracoV1" -- Chống trùng server Prehistoric
        State.CurrentTask = string.format(
            "🌋 [V7 - BƯỚC 1] Thiếu Egg (%d/%d) hoặc Bones (%d/%d) -> Chạy RealKid [AutoPrehistoricFully + ResetVolcano]...",
            curEgg, reqEgg, curBones, reqBones
        )
        UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
        StartRealKidWithMode("Prehistoric")
        return
    end

    -- ƯU TIÊN 2: Thiếu Blaze Ember -> Chạy auto_dragon_hunter
    if curEmber < reqEmber then
        if State.RealKidStarted and State.V7ActiveFarmStep and State.V7ActiveFarmStep ~= "DragonHunter" then
            State.CurrentTask = "✅ Đã đủ Egg & Bones! Đang Hop Low để chuyển sang farm Blaze Ember..."
            HopLowPlayerServer()
            task.wait(3)
            return
        end
        State.V7ActiveFarmStep = "DragonHunter"
        State.ActiveHistoricMode = nil
        State.CurrentTask = string.format(
            "🔥 [V7 - BƯỚC 2] Thiếu Blaze Ember (%d/%d) -> Chạy RealKid [auto_dragon_hunter: true]...",
            curEmber, reqEmber
        )
        UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
        StartRealKidWithMode("DragonHunter")
        return
    end

    -- ƯU TIÊN 3: Thiếu Dragon Scale -> Chạy auto_farm_materials + Dragon Scale
    if curScale < reqScale then
        if State.RealKidStarted and State.V7ActiveFarmStep and State.V7ActiveFarmStep ~= "FarmDragonScale" then
            State.CurrentTask = "✅ Đã đủ Blaze Ember! Đang Hop Low để chuyển sang farm Dragon Scale..."
            HopLowPlayerServer()
            task.wait(3)
            return
        end
        State.V7ActiveFarmStep = "FarmDragonScale"
        State.ActiveHistoricMode = nil
        State.CurrentTask = string.format(
            "🟢 [V7 - BƯỚC 3] Thiếu Dragon Scale (%d/%d) -> Chạy RealKid [auto_farm_materials: Dragon Scale]...",
            curScale, reqScale
        )
        UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
        StartRealKidWithMode("FarmDragonScale")
        return
    end

    -- BƯỚC 4: ĐÃ ĐỦ TOÀN BỘ NGUYÊN LIỆU CHO CẢ 2 ITEM -> TẮT REALKID & TWEEN TỚI DRAGON HUNTER NPC
    if State.RealKidStarted then
        State.CurrentTask = "🎉 Đã đủ toàn bộ nguyên liệu cho cả 2 vũ khí! Đang Hop Low để tắt RealKid và đi Craft..."
        UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
        HopLowPlayerServer()
        task.wait(3)
        return
    end

    State.CurrentTask = "🛠️ Đã đủ nguyên liệu! Đang Tween tới Dragon Hunter NPC (5863.27, 1209.43, 809.26) để Craft..."
    UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
    if TweenTo(CFG.DragonHunterPos, true) then
        State.CurrentTask = "✨ Đã đứng tại Dragon Hunter NPC! Đang thực hiện Craft Dragonheart & Dragonstorm..."
        UpdateV7UI(reqEgg, reqBones, reqEmber, reqScale)
        ExecuteCraftDragonWeapons()
    end
end

-- // ==============================================================================
-- // NÂNG CẤP HỆ THỐNG XÁC ĐỊNH RACE DRACO CHUẨN XÁC QUA PRIMORDIAL & DRAGON WIZARD
-- // (ĐÃ FIX ĐẦY ĐỦ CÁC HÀM UPDATE TASK UI, CHECK RAINBOW HAKI, GET ROOT PART)
-- // ==============================================================================

local function UpdateTaskUI(text)
    State.CurrentTask = tostring(text or "")
end

local function GetRootPart()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function FormatNumber(n)
    n = tonumber(n) or 0
    if n >= 1e6 then
        return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then
        return string.format("%.1fK", n / 1e3)
    end
    return tostring(n)
end

local function CheckRainbowHaki()
    if State.HasRainbowHaki then return true end
    if typeof(CheckRainbowSaviour) == "function" then
        local ok, val = pcall(CheckRainbowSaviour)
        if ok and val then
            State.HasRainbowHaki = true
            return true
        end
    end
    return false
end

local function CheckHasDracoV3()
    if State.DracoV3Verified then return true end

    -- 1. Kiểm tra trực tiếp trong Backpack (Hotbar) và Character (Đang cầm trên tay)
    local function ScanForPrimordial(container)
        if not container then return false end
        for _, item in ipairs(container:GetChildren()) do
            local nameLow = string.lower(item.Name)
            if string.find(nameLow, "primordial") or string.find(nameLow, "reign") then
                return true
            end
        end
        return false
    end

    if ScanForPrimordial(LocalPlayer:FindFirstChild("Backpack")) or (LocalPlayer.Character and ScanForPrimordial(LocalPlayer.Character)) then
        State.DracoV3Verified = true
        State.DracoV2Verified = true
        State.HasDracoRace = true
        State.DragonWizardChecked = true
        return true
    end

    -- 2. Quét Controller ItemReplication / Inventory nếu có
    pcall(function()
        local ItemReplication = require(ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("ItemReplicationController", 2))
        if ItemReplication and ItemReplication.GetItems then
            for key = 1, 6 do
                local items = ItemReplication:GetItems(key)
                if type(items) == "table" then
                    for k, v in pairs(items) do
                        local n = type(v) == "table" and (v.Name or v.ItemName or k) or (type(k) == "string" and k or tostring(v))
                        if string.find(string.lower(tostring(n)), "primordial") then
                            State.DracoV3Verified = true
                            State.DracoV2Verified = true
                            State.HasDracoRace = true
                            State.DragonWizardChecked = true
                            return true
                        end
                    end
                end
            end
        end
    end)

    return State.DracoV3Verified == true
end

local function GetDragonWizardCFrame()
    if workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Dragon Wizard") then
        local npc = workspace.NPCs["Dragon Wizard"]
        local hrp = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
        if hrp then return hrp.CFrame end
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc.Name == "Dragon Wizard" and desc:IsA("Model") then
            local hrp = desc:FindFirstChild("HumanoidRootPart") or desc:FindFirstChildWhichIsA("BasePart")
            if hrp then return hrp.CFrame end
        end
    end
    return (CFG and CFG.DragonWizardPos) or CFrame.new(5774.71, 1209.49, 808.84)
end

-- // ==============================================================================
-- // NÂNG CẤP CHECK DRAGON WIZARD REMOTE (CHUẨN UNPACK ARGS + AVAILABLEVQUEST)
-- // ==============================================================================
local function CheckDragonWizardRemote()
    local args = {
        {
            NPC = "Dragon Wizard",
            Command = "Speak"
        }
    }

    -- 1. Thử gọi qua WaitForChild an toàn
    local ok, res = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local modules = rs:WaitForChild("Modules", 3)
        local net = modules and modules:WaitForChild("Net", 3)
        local rf = net and net:WaitForChild("RF/InteractDragonQuest", 3)
        if rf and rf:IsA("RemoteFunction") then
            return rf:InvokeServer(unpack(args))
        end
    end)

    if ok and type(res) == "table" then
        return res
    end

    -- 2. Fallback gọi trực tiếp đường dẫn cố định
    local ok2, res2 = pcall(function()
        local rf = game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
        return rf:InvokeServer(unpack(args))
    end)

    if ok2 and type(res2) == "table" then
        return res2
    end

    -- 3. Fallback truyền trực tiếp dictionary args[1]
    local ok3, res3 = pcall(function()
        local rf = game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
        return rf:InvokeServer({
            NPC = "Dragon Wizard",
            Command = "Speak"
        })
    end)

    if ok3 and type(res3) == "table" then
        return res3
    end

    return nil
end

local function CheckHasDracoV2()
    return State.DracoV2Verified == true
end

local function InteractHornedManForV3()
    local root = GetRootPart()
    if not root then return end

    local hornedMan = workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Horned Man")
    if not hornedMan then
        for _, desc in ipairs(workspace:GetDescendants()) do
            if desc.Name == "Horned Man" and desc:IsA("Model") then
                hornedMan = desc
                break
            end
        end
    end

    local targetCF = CFrame.new(-12038.5, 332.2, -8856.4)
    if hornedMan then
        local hrp = hornedMan:FindFirstChild("HumanoidRootPart") or hornedMan:FindFirstChildWhichIsA("BasePart")
        if hrp then targetCF = hrp.CFrame end
    end

    local dist = (root.Position - targetCF.Position).Magnitude
    if dist > 25 then
        UpdateTaskUI(string.format("Draco V3: Đang bay đến Horned Man... (%d stud)", math.floor(dist)))
        TweenToPosition(targetCF.Position + Vector3.new(0, 3, 4))
        return
    end

    UpdateTaskUI("Draco V3: Đang tương tác Horned Man để nâng cấp V3...")
    RefreshRemotes()
    if CommF then
        pcall(function()
            CommF:InvokeServer("HornedMan", "Buy")
        end)
    end
    if InteractDragonQuest then
        pcall(function()
            InteractDragonQuest:InvokeServer({
                NPC = "Horned Man",
                Command = "Buy"
            })
        end)
    end
    task.wait(1)
end

local function HandleDracoV2Workflow()
    if State.DracoV2Verified then return end

    -- Lấy trực tiếp số Fire Flower đã đồng bộ với UI (State.CurrentFireFlower)
    local currentFlowers = GetMaterialCount("Fire Flower")

    -- Khởi tạo mốc ban đầu khi mới vào server
    if State.InitialFireFlower == nil then
        State.InitialFireFlower = currentFlowers
    end
    if State.LastFireFlowerCount == nil then
        State.LastFireFlowerCount = currentFlowers
    end
    if currentFlowers > (State.PeakFireFlower or 0) then
        State.PeakFireFlower = currentFlowers
    end

    -- 1. Kiểm tra nếu số hoa giảm đi >= 5 (Đã nộp 5 Fire Flower cho Dragon Wizard -> Chính thức đạt Draco V2)
    local flowerConsumed5 = (State.PeakFireFlower >= 5 and (State.PeakFireFlower - currentFlowers) >= 5)
        or (State.LastFireFlowerCount >= 5 and (State.LastFireFlowerCount - currentFlowers) >= 5)

    if flowerConsumed5 then
        State.DracoV2Verified = true
        State.FarmingDracoV2 = false
        State.LastFireFlowerCount = currentFlowers
        UpdateTaskUI("🎉 Đã nộp 5 Fire Flower -> CHÍNH THỨC ĐẠT DRACO V2! Đang Hop Low để refresh...")
        if typeof(HopLowPlayerServer) == "function" then
            HopLowPlayerServer()
            task.wait(3)
        end
        return
    end

    -- 2. Kiểm tra nếu nhặt thêm được >= 1 Fire Flower trong server hiện tại -> Hop Low ngay lập tức
    if currentFlowers > State.LastFireFlowerCount then
        local gained = currentFlowers - State.LastFireFlowerCount
        State.LastFireFlowerCount = currentFlowers
        UpdateTaskUI(string.format("🌸 Nhặt được +%d Fire Flower (Tổng: %d/5) -> Đang Hop Low Server...", gained, currentFlowers))
        if typeof(HopLowPlayerServer) == "function" then
            HopLowPlayerServer()
            task.wait(3)
        end
        return
    end

    State.LastFireFlowerCount = currentFlowers

    -- 3. Nếu đã đủ >= 5 Fire Flower và chưa bật RealKid -> Bay đến Dragon Wizard để nộp/mua V2
    -- (Hoặc để RealKid AutoDragoV2 tự bay tới nộp nếu RealKid đang chạy)
    State.FarmingDracoV2 = true
    UpdateTaskUI(string.format("🌸 Draco V2: Đang tìm Fire Flower (%d/5)...", currentFlowers))
    StartRealKidWithMode("DragoV2")
end

local function HandleAutoDracoWorkflow()
    -- =========================================================================
    -- BƯỚC 1: KIỂM TRA DRACO V3 (PRIMORDIAL REIGN) ĐẦU TIÊN
    -- Nếu sở hữu Primordial Reign thì 100% là V3, tuyệt đối không được báo V1!
    -- =========================================================================
    if CheckHasDracoV3() then
        State.DracoV3Verified = true
        State.DracoV2Verified = true
        State.HasDracoRace = true
        State.DragonWizardChecked = true

        -- Dọn dẹp tiến trình RealKid nếu trước đó đang bật nhầm
        if State.RealKidStarted and State.FarmingDracoV3 then
            UpdateTaskUI("Đã xác nhận Draco V3! Đang Hop Low để làm sạch tiến trình RealKid...")
            if typeof(HopLowPlayerServer) == "function" then
                HopLowPlayerServer()
            end
            return
        end

        -- Chuyển thẳng sang V7 Dragon Weapons Workflow (Craft Dragonheart / Dragonstorm)
        if typeof(HandleV7DragonWeaponsWorkflow) == "function" then
            HandleV7DragonWeaponsWorkflow()
        else
            UpdateTaskUI("Đã đạt Draco V3 (Sở hữu Primordial Reign) -> Sẵn sàng hoạt động V7!")
        end
        return
    end

    -- =========================================================================
    -- BƯỚC 2: CHƯA PHẢI V3 -> PHẢI TWEEN ĐẾN DRAGON WIZARD ĐỂ CHECK XÁC ĐỊNH RACE & QUEST
    -- Tuyệt đối không mặc định là V1 nếu chưa xác nhận qua Dragon Wizard!
    -- =========================================================================
    if not State.DragonWizardChecked then
        if not EnsureRealKidInactiveBeforeTween("Bay đến Dragon Wizard kiểm tra Race & Quest") then
            return
        end
        local wizardCF = GetDragonWizardCFrame()
        local root = GetRootPart()
        if not root then return end

        local dist = (root.Position - wizardCF.Position).Magnitude
        if dist > 25 then
            UpdateTaskUI(string.format("Đang bay đến Dragon Wizard để kiểm tra Race & Quest... (%d stud)", math.floor(dist)))
            TweenToPosition(wizardCF.Position + Vector3.new(0, 3, 4))
            return
        end

        -- Đã đến sát Dragon Wizard (<= 25 stud), gọi Remote tương tác Speak
        UpdateTaskUI("Đang tương tác với Dragon Wizard để xác định Race & Quest...")
        local res = CheckDragonWizardRemote()

        if res and type(res) == "table" then
            State.DragonWizardChecked = true
            local raceStr = tostring(res.Race or "")
            local questStr = tostring(res.AvailableVQuest or "")

            if string.find(string.lower(raceStr), "draco") then
                State.HasDracoRace = true

                -- Nếu AvailableVQuest chứa "V3" (V3, V3CantStart, V3InProgress) -> Đã là Draco V2!
                if string.find(questStr, "V3") then
                    State.DracoV2Verified = true
                    UpdateTaskUI("Dragon Wizard: Đã là Draco V2! Chuẩn bị làm Draco V3.")
                elseif string.find(questStr, "V2") then
                    State.DracoV2Verified = false
                    UpdateTaskUI("Dragon Wizard: Đang là Draco V1 (Nhiệm vụ V2InProgress) -> Tiến hành farm Fire Flower.")
                else
                    State.DracoV2Verified = false
                    UpdateTaskUI("Dragon Wizard: Sở hữu tộc Draco (V1) -> Chuẩn bị nhận/làm nhiệm vụ V2.")
                end
            else
                -- Chưa có tộc Draco -> Gọi remote DragonRace lấy Draco V1 ngay tại Dragon Wizard
                local args = {
                    {
                        NPC = "Dragon Wizard",
                        Command = "DragonRace"
                    }
                }
                pcall(function()
                    game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/InteractDragonQuest"):InvokeServer(unpack(args))
                end)
                task.wait(1)
                if string.find(string.lower(GetCurrentPlayerRace()), "draco") then
                    State.HasDracoRace = true
                    State.DracoV2Verified = false
                    UpdateTaskUI("Dragon Wizard: Đã nhận thành công tộc Draco (V1)!")
                else
                    State.HasDracoRace = false
                    State.DracoV2Verified = false
                    UpdateTaskUI("Dragon Wizard: Chưa sở hữu tộc Draco -> Bắt đầu tìm Dragon Egg cho V1.")
                end
            end
            task.wait(1)
            return
        else
            UpdateTaskUI("Đang kết nối lại với Dragon Wizard (thử lại sau giây lát)...")
            task.wait(1.5)
            return
        end
    end

    -- =========================================================================
    -- BƯỚC 3: XỬ LÝ THEO KẾT QUẢ ĐÃ XÁC ĐỊNH TỪ DRAGON WIZARD
    -- =========================================================================

    -- TRƯỜNG HỢP A: ĐÃ ĐẠT DRACO V2 -> TIẾN HÀNH LÀM NHIỆM VỤ DRACO V3
    if State.DracoV2Verified then
        -- 1. Kiểm tra Rainbow Haki (Rainbow Saviour trong mục SKIN)
        if not CheckRainbowHaki() then
            State.FarmingRainbowHaki = true
            UpdateTaskUI("Draco V2: Chưa có Rainbow Haki (SKIN) -> Chạy RealKid Main (AcceptRainbowQuest + AutoRainbowColors)...")
            StartRealKidWithMode("RainbowHaki")
            return
        end

        -- Nếu vừa lấy được Rainbow Haki trong lúc đang chạy RealKid lấy Rainbow Haki -> Hop Low ngay!
        if State.FarmingRainbowHaki or State.RealKidMode == "RainbowHaki" or State.RealKidMode == "Rainbow" then
            State.FarmingRainbowHaki = false
            UpdateTaskUI("🌈 Đã phát hiện có Rainbow Haki (Rainbow Saviour) khi đang chạy RealKid! Đang Hop Low Server...")
            HopLowPlayerServer()
            task.wait(3)
            return
        end

        -- 2. Kiểm tra đủ 3M Beli
        local currentBeli = GetCurrentPlayerBeli()
        if currentBeli < 3000000 then
            State.FarmingChestForBeli = true
            local beliStr = FormatNumber(currentBeli)
            UpdateTaskUI(string.format("Draco V3: Cần 3M Beli (Hiện có: %s) -> Chạy HopChest...", beliStr))
            StartRealKidWithMode("HopChest")
            return
        end

        if State.FarmingChestForBeli or State.RealKidMode == "HopChest" then
            State.FarmingChestForBeli = false
            UpdateTaskUI("💰 Đã đủ 3M Beli! Đang Hop Low Server để chuyển sang làm Draco V3...")
            HopLowPlayerServer()
            task.wait(3)
            return
        end

        -- 3. Đã đủ Rainbow Haki và 3M Beli -> Chạy RealKid AutoDragoV3 (Không lại chỗ Horned Man!)
        State.FarmingDracoV3 = true
        UpdateTaskUI("Draco V3: Đã đủ Rainbow Haki và 3M Beli -> Chạy RealKid [AutoDragoV3]...")
        StartRealKidWithMode("DragoV3")
        return
    end

    -- TRƯỜNG HỢP B: ĐÃ CÓ TỘC DRACO NHƯNG CHƯA ĐẠT V2 (ĐANG LÀ DRACO V1) -> FARM FIRE FLOWER
    if State.HasDracoRace then
        HandleDracoV2Workflow()
        return
    end

    -- TRƯỜNG HỢP C: CƠ CHẾ LẤY DRACO V1 (TWEEN ĐẾN DRAGON WIZARD CHẠY REMOTE, NẾU CHƯA CÓ MỚI CHẠY REALKID)
    if string.find(string.lower(GetCurrentPlayerRace()), "draco") then
        State.HasDracoRace = true
        if IsAnyRealKidActive() then
            UpdateTaskUI("🎉 Đã mở khóa tộc Draco V1! Đang Hop Low để refresh RealKid chuyển sang Draco V2...")
            HopLowPlayerServer()
            task.wait(3)
            return
        end
        HandleDracoV2Workflow()
        return
    end

    -- Nếu đang chạy RealKid thì không được tự tween, bắt buộc Hop Low để refresh
    if not EnsureRealKidInactiveBeforeTween("Bay đến Dragon Wizard lấy Draco V1") then
        return
    end

    local wizardCF = GetDragonWizardCFrame()
    local root = GetRootPart()
    if not root then return end

    local dist = (root.Position - wizardCF.Position).Magnitude
    if dist > 25 then
        UpdateTaskUI(string.format("Draco V1: Đang bay đến Dragon Wizard để lấy Draco V1... (%d stud)", math.floor(dist)))
        TweenToPosition(wizardCF.Position + Vector3.new(0, 3, 4))
        return
    end

    -- Sau khi tween đến dragon wizard chạy remote lấy Draco V1
    UpdateTaskUI("Draco V1: Đã đến Dragon Wizard, đang chạy remote DragonRace để lấy Draco V1...")
    local args = {
        {
            NPC = "Dragon Wizard",
            Command = "DragonRace"
        }
    }
    pcall(function()
        game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/InteractDragonQuest"):InvokeServer(unpack(args))
    end)
    task.wait(1.5)

    -- Kiểm tra lại sau khi gọi remote: nếu đã có Draco V1 thì chuyển sang V2
    if string.find(string.lower(GetCurrentPlayerRace()), "draco") then
        State.HasDracoRace = true
        UpdateTaskUI("🎉 Đã nhận thành công Draco V1 từ Dragon Wizard! Chuẩn bị làm Draco V2...")
        if IsAnyRealKidActive() then
            HopLowPlayerServer()
            task.wait(3)
            return
        end
        HandleDracoV2Workflow()
        return
    end

    -- Nếu chưa có draco v1 mới chạy realkid
    UpdateTaskUI("Draco V1: Chưa có Draco V1 -> Đang chạy RealKid tìm Dragon Egg...")
    StartRealKidWithMode("DragoV1")
end

-- ==============================================================================
-- ĐIỀU PHỐI BACK-HELP TRƯỚC KHI CHẠY NHIỆM VỤ BELT TIẾP THEO
-- ==============================================================================
local function CheckAndExecuteBackHelp(beltStatus, neededBelt)
    -- 1. Nếu bản thân vừa hoàn thành Orange hoặc Blue Belt (chế độ thường), ghi nhận vào file để giải phóng phòng
    if beltStatus["Orange"] then
        MarkMyBeltCompletedInFile(CFG.OrangeRoomsFile)
    end
    if beltStatus["Blue"] then
        MarkMyBeltCompletedInFile(CFG.BlueSessionFile)
    end

    -- 2. Kiểm tra Back-Help Orange Belt (Mở khóa khi đã hoàn thành Orange Belt)
    if beltStatus["Orange"] and neededBelt ~= "Orange" and State.BackHelpMode ~= "Blue" then
        local oData, oRoomId, oRole, oHelpee = FindOrMaintainBackHelpRoom(CFG.OrangeRoomsFile, "CloneTrade")
        if oData and oRoomId and oRole then
            State.BackHelpMode = "Orange"
            State.BackHelpTargetName = oHelpee
            DisableRealKidRuntimeFlags()
            local oRoom = oData.Rooms and oData.Rooms[tostring(oRoomId)]
            local helpeeInSameServer = (oHelpee and Players:FindFirstChild(oHelpee) ~= nil)
                or (oRoom and oRoom.Host and tostring(oRoom.Host.JobId) == tostring(game.JobId))
            if helpeeInSameServer and (State.RealKidStarted or State.RealKidHopStarted) then
                State.CurrentTask = string.format("🔄 [BACK-HELP ORANGE]: Thấy %s ngay trong server khi đang chạy RealKid -> Hop Low để refresh RealKid...", tostring(oHelpee))
                HopLowPlayerServer()
                task.wait(3)
                return true
            end
            HandleOrangeBeltWorkflow(true, oData, oRoomId, oRole, oHelpee)
            return true
        elseif State.BackHelpMode == "Orange" then
            ClearMyBackHelpRoleInFile(CFG.OrangeRoomsFile)
            State.BackHelpMode = nil
            State.BackHelpTargetName = nil
            State.HasAcceptedTrade = false
            State.WasSittingInTrade = false
            State.AddedFruitIds = {}
            State.AddedFruitCount = 0
        end
    end

    -- 3. Kiểm tra Back-Help Blue Belt (Mở khóa khi đã hoàn thành Blue Belt)
    if beltStatus["Blue"] and neededBelt ~= "Blue" and State.BackHelpMode ~= "Orange" then
        local bData, bRoomId, bRole, bHelpee = FindOrMaintainBackHelpRoom(CFG.BlueSessionFile, "GetBlueBelt")
        if bData and bRoomId and bRole then
            State.BackHelpMode = "Blue"
            State.BackHelpTargetName = bHelpee
            DisableRealKidRuntimeFlags()
            local bRoom = bData.Rooms and bData.Rooms[tostring(bRoomId)]
            local helpeeInSameServer = (bHelpee and Players:FindFirstChild(bHelpee) ~= nil)
                or (bRoom and bRoom.Host and tostring(bRoom.Host.JobId) == tostring(game.JobId))
            if helpeeInSameServer and (State.RealKidStarted or State.RealKidHopStarted) then
                State.CurrentTask = string.format("🔄 [BACK-HELP BLUE]: Thấy %s ngay trong server khi đang chạy RealKid -> Hop Low để refresh RealKid...", tostring(bHelpee))
                HopLowPlayerServer()
                task.wait(3)
                return true
            end
            HandleBlueBeltWorkflow(true, bData, bRoomId, bRole, bHelpee)
            return true
        elseif State.BackHelpMode == "Blue" then
            ClearMyBackHelpRoleInFile(CFG.BlueSessionFile)
            State.BackHelpMode = nil
            State.BackHelpTargetName = nil
            State.BlueBaselineCount = nil
        end
    end

    return false
end

-- ==============================================================================
-- VÒNG LẶP ĐIỀU KHIỂN CHÍNH (V6.2)
-- ==============================================================================
task.spawn(function()
    if not State.IsKeyValid then
        State.CurrentTask = "❌ SAI KEY DRACO! Vui lòng nhập đúng getgenv().KeyDraco ở ngoài."
        return
    end
    WaitForFastPlayerLoad()

    while State.Running do
        local okLoop, errLoop = pcall(function()
            -- 1. Quét danh sách toàn bộ 8 đai từ Inventory trước tiên (luôn cập nhật UI)
            local beltStatus, neededBelt, isInvReady = GetOwnedBelts()
            if not isInvReady or not neededBelt then
                State.CurrentTask = "⏳ Đang đồng bộ danh sách Belt từ Inventory..."
                return
            end

            State.CurrentNeededBelt = neededBelt

            -- Chốt kiểm tra nếu đang chạy RealKid lấy Rainbow Haki mà đã có Rainbow Saviour (SKIN) -> Hop Low ngay
            if (State.FarmingRainbowHaki or State.RealKidMode == "RainbowHaki" or State.RealKidMode == "Rainbow") and CheckRainbowHaki() then
                State.FarmingRainbowHaki = false
                State.CurrentTask = "🌈 Đã lấy xong Rainbow Haki (Rainbow Saviour)! Đang Hop Low Server..."
                HopLowPlayerServer()
                task.wait(3)
                return
            end

            -- 2. Kiểm tra trạng thái Timeout 30 phút & Sea 2 / Sea 3
            if CheckAndHandleDojoTimeout() then
                return
            end

            -- 3. Kiểm tra Dragon Talon 500 Mastery trước khi check Tiki Boss & làm 8 đai
            local dtMastery, hasDT = GetDragonTalonMastery()
            if not hasDT and (dtMastery or 0) < 500 then
                State.CurrentTask = "🔥 Chưa có Dragon Talon trong Inventory -> Đang Tween đến Uzoth để BuyDragonTalon..."
                if TweenTo(CFG.UzothPos, true) then
                    RefreshRemotes()
                    if CommF then
                        pcall(function() CommF:InvokeServer("BuyDragonTalon") end)
                    end
                    task.wait(1.0)
                    dtMastery, hasDT = GetDragonTalonMastery()
                end
                if not hasDT then
                    return
                end
            end

            if (dtMastery or 0) < 500 then
                if not hasDT then
                    State.CurrentTask = "🔥 Đang Tween đến Uzoth để trang bị Dragon Talon..."
                    if TweenTo(CFG.UzothPos, true) then
                        RefreshRemotes()
                        if CommF then
                            pcall(function() CommF:InvokeServer("BuyDragonTalon") end)
                        end
                        task.wait(1.0)
                    end
                    return
                end

                State.FarmingDragonTalonMastery = true
                if (os.time() - (State.LastFarmMasSessionWrite or 0)) >= (CFG.HistoricSessionInterval or 5) then
                    UpdateMyFarmMasSession(true)
                end

                local isMasCollided, masReason = CheckFarmMasCollision()
                if isMasCollided then
                    State.CurrentTask = string.format("⚠️ Né trùng server Farm Mastery 5/60s (%s) -> Đang Hop Low...", tostring(masReason))
                    UpdateMyFarmMasSession(false)
                    HopLowPlayerServer()
                    task.wait(3)
                    return
                end

                State.CurrentTask = string.format(
                    "🦴 Dragon Talon Mastery: %d/500 -> Chạy RealKid [auto_farm_general: Bones] (Né server 5/60s)...",
                    tonumber(dtMastery) or 0
                )
                StartRealKidWithMode("FarmBones")
                return
            else
                if State.FarmingDragonTalonMastery or State.RealKidMode == "FarmBones" then
                    State.FarmingDragonTalonMastery = false
                    UpdateMyFarmMasSession(false)
                    State.CurrentTask = string.format("🎉 Dragon Talon đã đạt %d/500 Mastery khi đang chạy RealKid Farm Bones! Đang Hop Low...", tonumber(dtMastery) or 500)
                    HopLowPlayerServer()
                    task.wait(3)
                    return
                end
                UpdateMyFarmMasSession(false)
            end
            -- 4. Kiểm tra AskKilledTikiBoss trước khi làm nhiệm vụ 8 đai (đã bọc timeout 2s)
            if not State.TikiBossKilled then
                if (os.clock() - State.LastTikiCheckTick) >= 3 then
                    State.LastTikiCheckTick = os.clock()
                    local tikiRes = InvokeAskKilledTikiBoss()
                    if tikiRes == true then
                        State.TikiBossKilled = true
                        if IsAnyRealKidActive() then
                            State.CurrentTask = "✅ AskKilledTikiBoss == true! Đang Hop Low để tắt RealKidHop trước khi đi nhận Quest Dojo..."
                            HopLowPlayerServer()
                            task.wait(3)
                            return
                        end
                    elseif tikiRes == false then
                        State.CurrentTask = string.format(
                            "🌊 AskKilledTikiBoss == false -> Đang chạy RealKidHop săn [%s]...",
                            CFG.RealKidHopDestination
                        )
                        StartRealKidHop(CFG.RealKidHopDestination)
                        return
                    elseif tikiRes == nil then
                        State.CurrentTask = "⏳ Đang kiểm tra trạng thái AskKilledTikiBoss..."
                        return
                    end
                else
                    return
                end
            elseif State.RealKidHopStarted then
                State.CurrentTask = "✅ Đã hoàn thành Tiki Boss nhưng RealKidHop đang chạy -> Đang Hop Low để refresh..."
                HopLowPlayerServer()
                task.wait(3)
                return
            end

            -- 5. Kiểm tra cơ chế Back-Help (Orange Belt / Blue Belt) ngay trước khi làm nhiệm vụ Belt tiếp theo
            if CheckAndExecuteBackHelp(beltStatus, neededBelt) then
                return
            end

            -- 6. Điều phối theo từng loại Đai cần làm hoặc chuyển sang Auto Draco khi đủ 8 Đai
            if neededBelt == "Orange" then
                HandleOrangeBeltWorkflow(false)
                return
            elseif neededBelt == "Blue" then
                HandleBlueBeltWorkflow(false)
                return
            elseif neededBelt == "Black" then
                HandleBlackBeltWorkflow()
                return
            elseif REALKID_SUPPORTED_BELTS[neededBelt] then
                HandleSupportedBeltWorkflow(neededBelt)
                return
            elseif neededBelt == "Completed (Max Belt)" then
                HandleAutoDracoWorkflow()
                return
            end
        end)
                if not okLoop and errLoop then
            State.CurrentTask = string.format("❌ [LỖI MAIN LOOP]: %s", tostring(errLoop))
        end
        task.wait(0.4)
    end
end)

-- ==============================================================================
-- LUỒNG KIỂM TRA & BẮN VOLCANO ROCK ĐỘC LẬP (ĐÃ TỐI ƯU TIẾT KIỆM CPU)
-- ==============================================================================
task.spawn(function()
    while State.Running do
        if not State.IsKeyValid then
            task.wait(1)
        elseif State.CurrentNeededBelt == "Black" or State.CurrentNeededBelt == "Completed (Max Belt)" then
            pcall(HandleVolcanoRockAction)
            task.wait(0.25)
        else
            StopVolcanoTween()
            task.wait(1.5)
        end
    end
end)


-- // ==============================================================================
-- // [HISTORIC-SESSION-DAEMON] CHU TRÌNH TỰ ĐỘNG NÉ TRÙNG SERVER 5/60S
-- // CHẠY CHO: DRACO V1, DRACO V2, DRACO V3 & BLACK BELT
-- // ==============================================================================
task.spawn(function()
    task.wait(3)
        while State.Running do
        task.wait(CFG.HistoricSessionInterval or 5)
        if not State.IsKeyValid then continue end
        pcall(function()
            local activeMode = (type(GetActiveHistoricMode) == "function") and GetActiveHistoricMode() or nil
            if activeMode then
                UpdateMyHistoricSession(true, activeMode)
                local collided, reason = CheckHistoricCollision(activeMode)
                if collided then
                    warn(string.format("[HISTORIC-COLLISION] Phát hiện clone cùng server (%s)! Đang nhả quyền và Hop server...", tostring(reason)))
                    UpdateMyHistoricSession(false, nil)
                    if type(HopLowPlayerServer) == "function" then
                        HopLowPlayerServer()
                    elseif type(HopServer) == "function" then
                        HopServer()
                    end
                    task.wait(10)
                end
            else
                if State.HistoricClaimTime then
                    UpdateMyHistoricSession(false, nil)
                end
            end
        end)
    end
end)
