local SkinShopRecommendCtrl = Class("SkinShopRecommendCtrl", ClassList.MiniUICommonNodeClass)
F12_RELOAD("SkinShopRecommendCtrl")

function SkinShopRecommendCtrl:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameLevel(2000)
  self.model = ClassList.SkinShopRecommendModel:new()
  self.view = ClassList.SkinShopRecommendView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.model:onLoad(_param)
  self.view:onLoad(_param)
  self:registerUIEvent()
  self.config = GetInst("SkinShopRecommendConfig")
  self:ReqRecommendedList()
end

function SkinShopRecommendCtrl:init(param)
  self.model:init(param)
  self.view:init(param)
end

function SkinShopRecommendCtrl:ChangeAvatarList()
  standReportEvent("22", "SHOP_AVATAR_RECOMMEND", "Refresh", "click")
  self:ReqRecommendedList(true)
end

function SkinShopRecommendCtrl:InitData()
end

function SkinShopRecommendCtrl:getModel()
  return self.model
end

function SkinShopRecommendCtrl:getView()
  return self.view
end

function SkinShopRecommendCtrl:onShow()
end

function SkinShopRecommendCtrl:onRemove()
  self.view:onRemove()
  self.lastReq = nil
end

function SkinShopRecommendCtrl:onHide()
end

function SkinShopRecommendCtrl:RefreshView()
  local recommendList = self.model:GetRecommendList()
  self.view.avatar_list:setNumItems(#recommendList)
end

function SkinShopRecommendCtrl:CloseView()
  GetInst("MiniUIManager"):CloseUI("SkinShopRecommendCtrl")
end

function SkinShopRecommendCtrl:HideView()
  GetInst("MiniUIManager"):HideUI("SkinShopRecommendCtrl")
end

local function getRandomList(n, num, source, compare)
  local map = {}
  local list = {}
  for i = 1, n do
    local r = math.random(i, n)
    local a = r
    if map[r] or source and compare and compare[source[r].skin_id] then
      a = map[r]
    end
    if num > #list then
      table.insert(list, a)
    end
    map[r] = map[i] or i
  end
  return list
end

function SkinShopRecommendCtrl:ReqRecommendedList(showtips)
  local nowTime = os.time()
  if self.lastReq and nowTime - self.lastReq < self.config:getOperateTime() then
    if showtips then
      ShowGameTips(GetS(70723))
    end
    return
  end
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "skinshop_recommend"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(data, userData)
    self:HandleData(data)
  end, nil, nil, true, true)
  self.lastReq = os.time()
end

function SkinShopRecommendCtrl:HandleData(data)
  local temp
  if data and data.ret == 0 then
    temp = data.skin_list
  else
    temp = self.config:getDefaultSkinList()
  end
  local length = #temp
  local recommendList = {}
  local recommendCount = self.config:getRecommendCount()
  if self:IsTodayFirtsEnterRecommend() then
    local artificialCout = self.config:getArtificialRecommendCount()
    local artificialData = self.config:getArtificialRecommend()
    local compare = {}
    if artificialCout >= #artificialData then
      artificialCout = #artificialData
      for key, value in pairs(artificialData) do
        table.insert(recommendList, value)
        compare[value.skin_id] = value
      end
    else
      local artificialList = getRandomList(#artificialData, artificialCout)
      for key, value in pairs(artificialList) do
        table.insert(recommendList, artificialData[value])
        compare[artificialData[value].skin_id] = artificialData[value]
      end
    end
    if recommendCount > #temp + artificialCout then
      recommendCount = #temp + artificialCout
    end
    local numberList = getRandomList(length, recommendCount - artificialCout, temp, compare)
    for key, value in pairs(numberList) do
      table.insert(recommendList, temp[value])
    end
  else
    if recommendCount > #temp then
      recommendCount = #temp
    end
    local numberList = getRandomList(length, recommendCount)
    for key, value in pairs(numberList) do
      table.insert(recommendList, temp[value])
    end
  end
  self.model:SetRecommendList(recommendList)
  local str = ""
  local cost = ""
  for key, value in pairs(recommendList) do
    local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(value.avatar_list)
    local costtotall = 0
    for k, v in pairs(customSkinDef) do
      if v.ownedTime ~= -1 and v.CostType == 2 then
        costtotall = costtotall + v.Num
      end
    end
    if str ~= "" then
      str = str .. ","
    end
    if cost ~= "" then
      cost = cost .. ","
    end
    str = str .. value.skin_id
    cost = cost .. costtotall
  end
  standReportEvent("22", "SHOP_AVATAR_RECOMMEND", "-", "view", {standby1 = str, standby2 = cost})
  self.view.avatar_list:setNumItems(recommendCount)
end

function SkinShopRecommendCtrl:AvatarItemRender(comp, idx, obj)
  idx = idx + 1
  local data = self.model:GetRecommendDataByIndex(idx)
  if data then
    local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(data.avatar_list)
    self.view:AvatarItemRender(obj, customSkinDef, idx, data.skin_id)
  else
    obj:setVisible(false)
  end
end

function SkinShopRecommendCtrl:registerUIEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.btn_change, UIEventType_Click, function()
    self:ChangeAvatarList()
  end)
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIComponents:setCallbackWithCaller(self.view.avatar_list, "GList.itemRenderer", self.AvatarItemRender, self)
end

function SkinShopRecommendCtrl:IsTodayFirtsEnterRecommend()
  local uin = AccountManager:getUin()
  local lastTime = getkv("LastEnterSkinShopRecommendTime" .. uin)
  local isFirst = false
  if lastTime == nil then
    isFirst = true
  elseif lastTime and lastTime ~= "" then
    local nowTime = os.date("%Y%m%d", os.time())
    lastTime = os.date("%Y%m%d", lastTime)
    if nowTime and lastTime and 0 < nowTime - lastTime then
      isFirst = true
    end
  end
  if isFirst then
    setkv("LastEnterSkinShopRecommendTime" .. uin, os.time())
  end
  return isFirst
end
