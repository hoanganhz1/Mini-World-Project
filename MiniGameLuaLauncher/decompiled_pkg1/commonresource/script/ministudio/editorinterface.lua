function NPCAITalkSendMessage(id, msg)
  SandboxLuaMsg.npcAiTalkSendMsg(id, msg)
end

function NPCAITalkGetMessage(id)
  SandboxLuaMsg.npcAiTalkGetMsg(id)
end

function GetRoleSkinsCount()
  return RoleSkinCsv:getNum()
end

function GetRoleSkinByIndex(index)
  local t = {}
  local skinDef = RoleSkinCsv:getByIndex(index)
  if skinDef == nil then
    return ""
  end
  t.ID = skinDef.ID
  t.Name = skinDef.Name
  t.Model = skinDef.Model
  t.AvtPartType = skinDef.AvtPartType
  t.TextureID = skinDef.TextureID
  t.Price = skinDef.Price[2]
  t.UseDays = skinDef.UseDays[2]
  t.MoneyType = skinDef.MoneyType[2]
  if skinDef.Head ~= nil then
    t.Head = "ui/roleicons/" .. skinDef.Head .. ".png"
  end
  return JSON:encode(t)
end

function GetRoleSkinById(id)
  local t = {}
  local skinDef = RoleSkinCsv:get(id)
  if skinDef == nil then
    return ""
  end
  t.ID = skinDef.ID
  t.Model = skinDef.Model
  t.AvtPartType = skinDef.AvtPartType
  t.Name = skinDef.Name
  t.TextureID = skinDef.TextureID
  t.Price = skinDef.Price[2]
  t.UseDays = skinDef.UseDays[2]
  t.MoneyType = skinDef.MoneyType[2]
  if skinDef.Head ~= nil then
    t.Head = "ui/roleicons/" .. skinDef.Head .. ".png"
  end
  return JSON:encode(t)
end

function GetRoleSkinByName(name)
  local t = {}
  local skinDef = RoleSkinCsv:findByName(name)
  if skinDef == nil then
    return ""
  end
  t.ID = skinDef.ID
  t.Name = skinDef.Name
  t.TextureID = skinDef.TextureID
  t.Model = skinDef.Model
  t.AvtPartType = skinDef.AvtPartType
  t.Price = skinDef.Price[2]
  t.UseDays = skinDef.UseDays[2]
  t.MoneyType = skinDef.MoneyType[2]
  if skinDef.Head ~= nil then
    t.Head = "ui/roleicons/" .. skinDef.Head .. ".png"
  end
  return JSON:encode(t)
end

BUY_ROLE_SKIN_STR = "STUDIO_BuyRoleSkinResult"

function BuyRoleSkin(id, costType, costNum)
  local function send(ok, code, msg)
    local context = MNSandbox.SandboxContext()
    
    context:SetData_Bool("isSuccessed", ok)
    context:SetData_String("msg", msg)
    context:SetData_Number("rect", code)
    MiniLog("MiniStudio BuyRoleSkin = ", ok, id, costType)
    SandboxLua.eventDispatcher:Emit(nil, BUY_ROLE_SKIN_STR, context)
  end
  
  local skinDef = RoleSkinCsv:get(id)
  if skinDef == nil then
    send(false, -2, "invalid id")
    return
  end
  
  local function buySucCallBack()
    send(true, 0, "")
  end
  
  local function buyFailCallBack(code)
    local str = ""
    if code == nil then
      code = -9999
      str = "rect falied without code"
    else
      str = GetS(t_ErrorCodeToString[code])
    end
    send(false, code, str)
  end
  
  local needNum = skinDef.Price[2]
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  if 0 < needNum and needNum > hasNum then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    
    local function callback(btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost, 1)
    send(false, -1, "Insufficient funds")
    return
  end
  MiniLog("MiniStudio BuyRoleSkin =", id, costType, costNum)
  MinistudioBuyRoleSkin(id, 3, costType, costNum, nil, buySucCallBack, buyFailCallBack, nil)
end

AvatarDefs = {}
AvatarDefsWithId = {}
N = 10
AvatarInit = false
local MiniStudioSeatId

function AvatarInit(path)
  local list = GetInst("ShopDataManager"):GetSkinPartDefs()
  if list ~= nil and AvatarInit == false then
    AvatarInit = true
  end
  MiniStudioSeatId = GetInst("ShopDataManager"):findSeatIdByName(1, "MiniStudio")
  for i = 1, N do
    AvatarDefs[i] = {}
  end
  for i = 1, #list do
    local avatar = list[i]
    if avatar.Part ~= 0 then
      local itemDef = ItemDefCsv:get(tonumber(avatar.AstringID) or 0) or {}
      if itemDef ~= nil and itemDef.Name ~= nil and itemDef.Name ~= "" then
        avatar.ModelName = itemDef.Name
      end
      if avatar.ModelName == nil then
        avatar.ModelName = ""
      end
      if avatar.Num == nil then
        avatar.Num = 0
      end
      if avatar.ModelID == nil then
        avatar.ModelID = 0
      end
      if avatar.photo == nil then
        avatar.photo = "ui/roleicons/avatarIconDefault.png"
      elseif string.find(avatar.photo, "ui/roleicons") == nil then
        avatar.photo = "ui/roleicons/avatar_icon1000_" .. avatar.ModelID .. ".png"
      end
      table.insert(AvatarDefs[avatar.Part] or {}, avatar)
      AvatarDefsWithId[avatar.ModelID] = avatar
    end
  end
end

function GetAvatarByModelId(modelId)
  local avatar = AvatarDefsWithId[modelId] or {}
  if avatar ~= nil then
    local str = JSON:encode(avatar)
    return str
  end
  return ""
end

function GetAvatarCountByPart(part)
  if part ~= 0 then
    local avatar = AvatarDefs[part] or {}
    local s = #avatar
    return #avatar
  end
  return 0
end

function GetAvatarByPartIndex(part, index)
  local list = AvatarDefs[part] or {}
  if part ~= 0 and index <= #list then
    local avatar = AvatarDefs[part][index]
    local str = JSON:encode(avatar)
    return str
  end
  return ""
end

function MinistudioBuyRoleSkin(id, buyType, costType, costNum, disCountIndex, buySucCallBack, buyFailCallBack, itemID)
  GetInst("ShopService"):NotifyServerBuySkin(id, buyType, costType, costNum, disCountIndex, buySucCallBack, buyFailCallBack, itemID)
end

BUY_AVATAR_STR = "STUDIO_BuyAvatarResult"

function BuyAvatar(id, costType)
  local avatar = AvatarDefsWithId[id] or {}
  
  local function send(ok, code, msg)
    local context = MNSandbox.SandboxContext()
    context:SetData_Bool("isSuccessed", ok)
    context:SetData_String("msg", msg)
    context:SetData_Number("rect", code)
    MiniLog("MiniStudio BuyAvatar = ", ok, id, costType)
    SandboxLua.eventDispatcher:Emit(nil, BUY_AVATAR_STR, context)
  end
  
  MiniLog("MiniStudio BuyAvatar =", id, costType)
  if avatar == nil then
    send(false, -2, "invalid id")
    return
  end
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local needNum = avatar.Num
  if 0 < needNum and hasNum < needNum then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    
    local function callback(btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost, 1)
    send(false, -1, "Insufficient funds")
    return
  end
  
  local function buySucCallBack()
    local ownedData = {
      AuthorUin = 1000,
      ExpireTime = -1,
      Part = avatar.Part,
      ModelID = avatar.ModelID
    }
    local t = {}
    table.insert(t, ownedData)
    GetInst("ShopDataManager"):SetSkinPartOwnedFlag(t)
    send(true, 0, "")
  end
  
  local function buyFailCallBack(code)
    local str = ""
    if code == nil then
      code = -9999
      str = "rect falied without code"
    else
      str = GetS(t_ErrorCodeToString[code])
    end
    send(false, code, str)
  end
  
  GetInst("ShopService"):Avatar_skin_buy(id, costType, buySucCallBack, buyFailCallBack)
end

DOWNLOAD_AVATAR_STR = "STUDIO_DownloadAvatarResResult"

function DownloadAvatarRes(userId, partID, modelId)
  if not EnableShopSkinPartDownload then
    return
  end
  local partDef = {}
  partDef.ModelID = modelId
  
  local function downloadCallback()
    local context = MNSandbox.SandboxContext()
    context:SetData_Number("userId", userId)
    context:SetData_Number("partID", partID)
    context:SetData_Number("modelId", modelId)
    SandboxLua.eventDispatcher:Emit(nil, DOWNLOAD_AVATAR_STR, context)
  end
  
  local function getResCallback()
    GetInst("ShopService"):NewDownloadSkinPartRes(modelId, downloadCallback)
  end
  
  GetInst("ShopService"):GetServerPartResInfo(getResCallback, {partDef})
end

local function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function YueShangMatch(uin)
  local reqParams = {
    act = "enjoy_match_query_data",
    act_id = "enjoy_match",
    encrypt_ver = 3,
    json = 1
  }
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    uin_ = get_default_uin()
  end
  if uin_ ~= uin then
    reqParams.op_uin = uin
  end
  if param then
    for key, value in pairs(param) do
      reqParams[key] = urlEncode(value)
    end
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  local url = paramStr .. "&md5=" .. md5
  return url
end

function GetSunLightPlanUrl(uins)
  local reqParams = {
    act = "query_avatar_collect_rank",
    rank_id = 1001,
    uins = uins,
    json = 1
  }
  if reqParams.uins then
    reqParams.uins = urlEncode(reqParams.uins)
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  local url = paramStr .. "&md5=" .. md5
  return url
end

function PlayAdvertising(uin)
  local callbackevent = {
    name = "MiniStudioAD_PlayAd",
    params = {
      def = {
        msgStr = "MiniStudioAD_PlayAd"
      }
    }
  }
  local tdata = {
    adname = "MiniStudioAD",
    triggerevent = callbackevent,
    triggerid = 3160005
  }
  ScriptSupportTask:sendTaskToPlayer(uin, SSTASKID.PLAYER_ADVERTISING, tdata)
end

function __split(str, reps)
  local r = {}
  if str == nil then
    return nil
  end
  string.gsub(str, "[^" .. reps .. "]+", function(w)
    table.insert(r, w)
  end)
  return r
end

function SaveSeatInfo(avatarIdsStr, targetSeatId)
  local function saveCallback(seatId, code, msg)
    MiniStudioSeatId = seatId
    
    local context = MNSandbox.SandboxContext()
    context:SetData_String("modelId", avatarIdsStr)
    context:SetData_String("msg", msg)
    context:SetData_Number("seatId", seatId or -1)
    context:SetData_Number("code", code)
    SandboxLua.eventDispatcher:Emit(nil, "STUDIO_SaveSeatInfoCallback", context)
  end
  
  local avatarIds = __split(avatarIdsStr, ";")
  if avatarIds == nil then
    return
  end
  if targetSeatId ~= nil then
    local isvalid = GetInst("ShopDataManager"):IsValidSeatId(1, targetSeatId)
    if isvalid == false then
      saveCallback(targetSeatId, -2, "invalid seatId")
    end
  end
  local seatId = targetSeatId or nil
  local seatInfo = {}
  if seatId == nil and MiniStudioSeatId ~= nil and GetInst("ShopDataManager"):IsValidSeatId(1, MiniStudioSeatId) then
    seatId = MiniStudioSeatId
  end
  seatInfo.name = "MiniStudio"
  if seatId == nil then
    seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
    seatId = seatId or GetInst("ShopDataManager"):FindEmptySeatId(1, true)
  end
  if seatId == nil then
    saveCallback(targetSeatId, -1, "not find empty seatId")
  end
  seatInfo.seatid = seatId
  if not seatInfo.skin then
    seatInfo.skin = {}
  end
  if #avatarIds == 1 then
    local id = tonumber(avatarIds[1])
    local skinDef = RoleSkinCsv:get(id)
    if skinDef ~= nil then
      seatInfo.skinID = skinDef.ID
      avatarIds = {}
    end
  end
  for i = 1, #avatarIds do
    local avatarId = tonumber(avatarIds[i])
    local avatar = AvatarDefsWithId[avatarId] or {}
    if avatar ~= nil and tonumber(avatar.Part) > 0 and 0 < avatar.ModelID then
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(avatar.ModelID)
      if partDef then
        seatInfo.skin[avatar.Part] = {
          cfg = partDef,
          skin = partDef.serverData
        }
      end
    end
  end
  
  local function func()
    local SeatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatId)
    GetInst("ActorSkinBodyManager"):UseCustomSkin(SeatInfo, function(code)
      if code == 0 then
        saveCallback(seatId, 0, "")
      else
        saveCallback(nil, -1, "")
        GetInst("ShopDataManager"):ClearSkinSeatInfo(seatId)
      end
    end)
  end
  
  GetInst("ActorSkinBodyManager"):SaveSeatInfo(seatInfo, func)
end

function ShowTopDeveloperGoodsBuyDialog(productid, productdesc, productsnum)
  if productid == -1 then
    return
  end
  MiniLog("Studio Show Top Developer Goods id=" .. productid .. " desc=" .. productdesc .. " num=" .. productsnum)
  if WorldMgr and WorldMgr:isNewSandboxNodeGameRunMode() then
    local tdata = {
      product_id = productid,
      itype = 4,
      desc = productdesc,
      goodsNum = productsnum,
      isStudio = true
    }
    GameVmInterface:OpenDevStudioProduct(tdata)
  end
end

function StudioBuyStudioGoodResultEmit(code, msg, goodsid, playerid, goodsnum)
  local context = MNSandbox.SandboxContext()
  context:SetData_Number("code", code)
  context:SetData_String("msg", msg)
  context:SetData_Number("goodsid", goodsid)
  context:SetData_Number("playerid", playerid)
  context:SetData_Number("goodsnum", goodsnum)
  SandboxLua.eventDispatcher:Emit(nil, "STUDIO_BuyStudioGoodResult", context)
end
