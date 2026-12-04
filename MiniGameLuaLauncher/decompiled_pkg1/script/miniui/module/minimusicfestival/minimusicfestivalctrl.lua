local MiNiMusicFestivalCtrl = Class("MiNiMusicFestivalCtrl", ClassList.UIBaseCtrl)
local instance

function MiNiMusicFestivalCtrl:Create(param)
  return ClassList.MiNiMusicFestivalCtrl.new(param)
end

function MiNiMusicFestivalCtrl:Init(param)
  self.define.defaultSeatInfo = {
    scale = 1,
    texture = nil,
    seatid = 0,
    status = "used",
    name = GetS(9255),
    ts = 0
  }
end

local strs = {
  "\232\191\183\228\189\160\233\159\179\228\185\144\232\138\130",
  "\232\138\177\229\176\143\230\165\188\229\144\136\229\165\143\228\188\154",
  "\231\148\181\233\159\179\230\180\190\229\175\185",
  "\233\159\179\228\185\144\229\156\176\229\155\190\229\164\167\232\181\143",
  "\233\159\179\231\172\166\229\149\134\229\186\151"
}
local indexName = {mengyuan = 2, aiqiyi = 1}

function MiNiMusicFestivalCtrl:Start()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modelview, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
  self.showTabId = {}
  local tabNum = 0
  for i = 0, 3 do
    if GetInst("MiNiMusicFestivalDataMgr"):GetTabShowTime(i) then
      table.insert(self.showTabId, i)
    end
  end
  table.insert(self.showTabId, 4)
  self.view.widgets.n0:setNumItems(#self.showTabId)
  self.view:InitActor()
  local param = self.param or {}
  self.curIndex = param.startIdx or 0
  local find = false
  for i, v in ipairs(self.showTabId) do
    if v == self.curIndex then
      find = true
    end
  end
  if not find then
    self.curIndex = self.showTabId[1]
  end
  for i = 1, #self.showTabId do
    local itemObj = self.view.widgets.n0:getChildAt(i - 1)
    local title1 = itemObj:getChild("title1")
    title1:setText(strs[self.showTabId[i] + 1])
    local title2 = itemObj:getChild("title2")
    title2:setText(strs[self.showTabId[i] + 1])
    GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_Click, function(obj, context)
      local controller = self.view.root:getController("c1")
      controller:setSelectedIndex(self.showTabId[i])
      self:ChangeController(self.showTabId[i])
      self:RefreshBtnSelect()
    end)
  end
  self.view.widgets.shopList:setNumItems(#GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods - 1)
  local nodeItem
  for i = 1, #GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods - 1 do
    nodeItem = self.view.widgets.shopList:getChildAt(i - 1)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem:getChild("n13"), UIEventType_RollOver, function(obj, context)
      self:ShowItemTips(_, obj, _)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem:getChild("n13"), UIEventType_RollOut, function(obj, context)
      self:HideItemTips()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem:getChild("n13"), UIEventType_Click, function(obj, context)
      self:ShowMobileTips_OnClick(obj, context)
    end)
  end
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.mengyuanOpenRoot:makeFullScreen()
  self.view.widgets.mengyuanOpenRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.mengyuanOpenRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.mUSICRoot:makeFullScreen()
  self.view.widgets.mUSICRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.mUSICRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.aiQiYiRoot:makeFullScreen()
  self.view.widgets.aiQiYiRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.aiQiYiRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.aiqiyiOpenRoot:makeFullScreen()
  self.view.widgets.aiqiyiOpenRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.aiqiyiOpenRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.shopRoot:makeFullScreen()
  self.view.widgets.shopRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.shopRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.apQiYiCloseRoot:makeFullScreen()
  self.view.widgets.apQiYiCloseRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.apQiYiCloseRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.musicMapRoot:makeFullScreen()
  self.view.widgets.musicMapRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.musicMapRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.appointmentRoot:makeFullScreen()
  self.view.widgets.appointmentRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.appointmentRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.view.widgets.tutorialRoot:makeFullScreen()
  self.view.widgets.tutorialRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.widgets.tutorialRoot:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  standReportEvent("9805", "MUSIC_CARNIVAL_TOP", "Carnivalui", "view")
end

function MiNiMusicFestivalCtrl:DoUpdate()
  if self.curIndex == indexName.mengyuan then
    self.view.widgets.cntText:setText(GetInst("MiNiMusicFestivalDataMgr"):GetOpenRestTimeXumengyuan())
    if GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
      local controller = self.view.widgets.mengyuanOpenRoot:getController("c1")
      controller:setSelectedIndex(1)
    else
      local controller = self.view.widgets.mengyuanOpenRoot:getController("c1")
      controller:setSelectedIndex(0)
    end
    if GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
      self.view.widgets.countDownDesc:setText("\230\188\148\229\148\177\228\188\154\231\187\147\230\157\159\229\128\146\232\174\161\230\151\182")
      self.view.widgets.cntText:setText(GetInst("MiNiMusicFestivalDataMgr"):GetTimeXumengyuanEndTime())
    else
      self.view.widgets.countDownDesc:setText("\230\188\148\229\148\177\228\188\154\229\188\128\229\144\175\229\128\146\232\174\161\230\151\182")
    end
  end
end

function MiNiMusicFestivalCtrl:Refresh()
  local itemNum = GetInst("MiNiMusicFestivalDataMgr"):GetMusicItemNum()
  self.view.widgets.itemNum:setText(itemNum .. "")
  local controller = self.view.root:getController("c1")
  controller:setSelectedIndex(self.curIndex)
  self:ChangeController(self.curIndex)
  self:RefreshBtnSelect()
  self:CheckTutorial()
end

function MiNiMusicFestivalCtrl:RefreshNum()
  local itemNum = GetInst("MiNiMusicFestivalDataMgr"):GetMusicItemNum()
  self.view.widgets.itemNum:setText(itemNum .. "")
end

function MiNiMusicFestivalCtrl:RefreshBtnSelect()
  for i = 1, #self.showTabId do
    local itemObj = self.view.widgets.n0:getChildAt(i - 1)
    local c1 = itemObj:getController("c1")
    if self.showTabId[i] == self.curIndex then
      c1:setSelectedIndex(0)
    else
      c1:setSelectedIndex(1)
    end
    itemObj:getChild("n3"):setVisible(false)
    if self.showTabId[i] == indexName.mengyuan and self.curIndex ~= indexName.mengyuan and GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
      itemObj:getChild("n3"):setVisible(true)
    end
  end
end

function MiNiMusicFestivalCtrl:Reset()
  GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  self.schedulerKey = nil
end

function MiNiMusicFestivalCtrl:FGUIHandleEvent(eventName)
  print(" MiNiMusicFestivalCtrl:FGUIHandleEvent ", eventName)
end

function MiNiMusicFestivalCtrl:N0ClickItem(obj, content)
end

function MiNiMusicFestivalCtrl:N1Click()
  GetInst("MiniUIManager"):CloseUI("MiNiMusicFestivalAutoGen")
end

function MiNiMusicFestivalCtrl:N0ItemRenderer(comp, idx, obj)
end

function MiNiMusicFestivalCtrl:BtnTutorialReceiveClick()
  local musicList = GetInst("MiNiMusicFestivalDataMgr"):GetMusicMissionList()
  local firstTask = musicList[1]
  if firstTask.status == 1 then
    GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.award_num
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {id = 12933, num = itemNum}
        }, "")
        self:RefreshNum()
        self:RefreshMusic()
      else
        self:ShowMsg(ret.msg)
      end
    end, firstTask.id, "music_miniw")
    standReportEvent("9805", "FESTIVAL_TASK", "Lotterybutton", "click")
  end
  setkv("musicfestival", 1)
  self.view.widgets.tutorialRoot:setVisible(false)
end

function MiNiMusicFestivalCtrl:MUSICRootN3ClickItem(obj, content)
end

function MiNiMusicFestivalCtrl:MUSICRootN3ItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local index = idx
  local receive = item:getChild("n3")
  local share = item:getChild("n7")
  local shareText = share:getChild("n1")
  local haveReceived = item:getChild("n8")
  local title = item:getChild("n1")
  local musicNum = item:getChild("n4")
  local progress = item:getChild("n5")
  local controller = item:getController("c1")
  local musicList = GetInst("MiNiMusicFestivalDataMgr"):GetMusicMissionList()
  local taskData = musicList[idx + 1]
  title:setText(taskData.name)
  musicNum:setText("x" .. taskData.bonus[1].num)
  progress:setText("\232\191\155\229\186\166" .. taskData.progress .. "/" .. taskData.target)
  print("MUSICRootN3N3_______status = " .. taskData.status)
  local btn_status = taskData.status
  local event = taskData.event
  if btn_status == 0 then
    controller:setSelectedIndex(0)
    if event == 18 then
      controller:setSelectedIndex(1)
    elseif event == 28 then
      shareText:setText("\228\189\191\231\148\168")
    elseif event == 30 or event == 9 then
      shareText:setText("\229\137\141\229\190\128")
    elseif event == 26 then
      shareText:setText("\232\167\130\231\156\139")
    elseif event == 29 then
      shareText:setText("\229\136\134\228\186\171")
    end
  elseif btn_status == 1 then
    controller:setSelectedIndex(1)
  elseif btn_status == 2 then
    controller:setSelectedIndex(2)
  end
  self:RemoveListener(receive)
  self:RemoveListener(share)
  self:RemoveListener(haveReceived)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(share, UIEventType_Click, function(obj, context)
    if event == 30 or event == 9 then
      if taskData.gain_item then
        GetInst("UIManager"):Open("Shop", {tabType = 2})
        GetInst("UIManager"):Open("ShopSkinDisplay", {
          skinId = taskData.gain_item,
          tabType = 1
        })
      else
        global_jump_ui(11)
        self.view.root:SetFrameStrata(FS_MEDIUM)
        self.view.root:SetFrameLevel(1)
      end
    elseif event == 26 then
      local function callBack()
        local param = {}
        
        param.event = 26
        param.count = 1
        param.festival_type = "music_miniw"
        GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param, function()
          self:RefreshMusic()
        end)
        local adIndex = 34
        AccountManager:ad_finish(adIndex)
        StatisticsAD("finish", adIndex)
      end
      
      local adIndex = 34
      if not t_ad_data.canShow(adIndex) then
        ShowGameTipsWithoutFilter("\229\185\191\229\145\138\230\156\170\229\138\160\232\189\189\229\174\140\230\136\144")
        return
      end
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(adIndex)
      if curWatchADType then
        t_ad_data.curADCallBack = callBack
        StatisticsAD("onclick", adIndex)
        Advertisement:request(curWatchADType, id, adIndex)
      else
        print("MiNiMusicFestivalCtrl:ADBtnClicked: no curWatchADType")
      end
    elseif event == 28 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_music_popup"
      })
      GetInst("MiniUIManager"):OpenUI("music_sharenum", "miniui/miniworld/music_popup", "music_sharenumAutoGen", {
        c_index = 2,
        code = "",
        count = taskData.bonus[1].num
      })
    elseif event == 29 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_music_popup"
      })
      GetInst("MiniUIManager"):OpenUI("music_sharenum", "miniui/miniworld/music_popup", "music_sharenumAutoGen", {c_index = 1})
    elseif event == 24 then
      ShowGameTipsWithoutFilter("\229\136\134\228\186\171\233\159\179\228\185\144\229\152\137\229\185\180\229\141\142\230\180\187\229\138\168")
    end
  end)
  share:setCustomData({
    key = tonumber(key)
  })
  key = GetInst("MiniUIEventDispatcher"):addEventListener(receive, UIEventType_Click, function(obj, context)
    local itemNum = GetInst("MiNiMusicFestivalDataMgr"):GetMusicItemNum()
    local add = taskData.bonus[1].num
    local total = itemNum + add
    self.view.widgets.itemNum:setText(total .. "")
    GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.award_num
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {id = 12933, num = itemNum}
        }, "")
        self:RefreshMusic()
      else
        self:ShowMsg(ret.msg)
      end
    end, taskData.id, "music_miniw")
    local standby = {}
    standby.standby1 = taskData.id + 10
    standReportEvent("9805", "FESTIVAL_TASK", "Lotterybutton", "click", standby)
  end)
  receive:setCustomData({
    key = tonumber(key)
  })
  if event == 26 then
    local adIndex = 34
    if t_ad_data.canShow(adIndex) then
      AccountManager:ad_show(adIndex)
    end
  end
end

function MiNiMusicFestivalCtrl:RefreshMusic()
  local cntText = self.view.widgets.cntText
  self.view.widgets.mUSICRootN3:setNumItems(#GetInst("MiNiMusicFestivalDataMgr"):GetMusicMissionList())
  self.view:UpdateMusicBg()
  self:CheckTutorial()
  self:RefreshNum()
end

function MiNiMusicFestivalCtrl:CheckTutorial()
  local controller = self.view.root:getController("c1")
  if controller:getSelectedIndex() ~= 0 then
    self.view.widgets.tutorialRoot:setVisible(false)
    return
  end
  local kv = getkv("musicfestival") or 0
  if kv == 0 then
    local musicList = GetInst("MiNiMusicFestivalDataMgr"):GetMusicMissionList()
    local firstTask = musicList[1]
    if firstTask.status == 1 then
      self.view.widgets.tutorialRoot:setVisible(true)
    else
      self.view.widgets.tutorialRoot:setVisible(false)
    end
  else
    self.view.widgets.tutorialRoot:setVisible(false)
  end
end

function MiNiMusicFestivalCtrl:shopInit(param)
end

function MiNiMusicFestivalCtrl:ShowItemTips(index, obj, select_grid_index)
  if GetClientInfo():isPC() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
  end
end

function MiNiMusicFestivalCtrl:HideItemTips()
  if GetClientInfo():isPC() and getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
  end
end

function MiNiMusicFestivalCtrl:ShowMobileTips_OnClick(obj, context)
  if GetClientInfo():isMobile() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
  end
end

function MiNiMusicFestivalCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetActorView():getRotateAngle()
end

function MiNiMusicFestivalCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorViewDef = self.define.actorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + self.rotateAngle
    actorView:setRotateAngle(angle)
  end
end

local modelViewData = {
  yawAngle = 0,
  pitchAngle = 0,
  cameraX = 0,
  cameraY = 0,
  cameraZ = 0,
  rotateDir = "",
  modelScale = 1,
  viewAngle = 0
}
local start_pos = {x = 0, y = 0}
local view_radius = 5000

function MiNiMusicFestivalCtrl:modelviewTouchBegin(obj, context)
  local comp = self.view.widgets.modelview
  local viewUI = comp:getOrInitModelView()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  local pos = viewUI:getCameraPosition()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = pos.x, pos.y, pos.z
  modelViewData.rotateDir = ""
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  Log("FUIModelView Touch Test ---- Begin --- start_pos:x " .. start_pos.x .. " ,y " .. start_pos.y)
  Log("FUIModelView Touch Test ---- Begin --- modelViewData:cameraX " .. modelViewData.cameraX .. " ,cameraY " .. modelViewData.cameraY .. " ,cameraZ " .. modelViewData.cameraZ .. " ,yawAngle " .. modelViewData.yawAngle .. " ,pitchAngle " .. modelViewData.pitchAngle)
end

function MiNiMusicFestivalCtrl:modelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  Log("FUIModelView Touch Test ---- Move --- cur_pos: x " .. cur_pos.x .. " ,y " .. cur_pos.y)
  local comp = self.view.widgets.modelview
  local viewUI = comp:getOrInitModelView()
  local viewData = modelViewData
  local deltaY = cur_pos.y - start_pos.y
  local deltaX = cur_pos.x - start_pos.x
  if viewData.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      viewData.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      viewData.rotateDir = "horizontal"
    end
  end
  if viewData.rotateDir == "horizontal" then
    local angleX = viewData.yawAngle + deltaX
    viewUI:setRotateAngle(-angleX)
    local r = view_radius
    local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
    Log("FUIModelView Touch Test ---- Move --- angleX " .. angleX .. ", x " .. x .. ", z " .. z)
    Log("FUIModelView Touch Test ---- Move --- camera pos x " .. -x .. ", y " .. viewData.cameraY .. ", z" .. -z)
  end
end

function MiNiMusicFestivalCtrl:N25N6ClickItem(obj, content)
end

function MiNiMusicFestivalCtrl:ShopRootN13Click()
  if GetInst("MiNiMusicFestivalDataMgr"):HaveSkin() then
    ShowGameTips("\229\183\178\230\139\165\230\156\137")
    return
  end
  local param = {}
  param.item_id = 1
  param.item_num = 1
  GetInst("MiNiMusicFestivalDataMgr"):exchangeStoreTask(param, function(ret)
    if ret.ret == 0 then
      local data = GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods[1]
      local partIds = {}
      for i, v in ipairs(data.items) do
        local itemDef = ItemDefCsv:get(v.id)
        if itemDef then
          table.insert(partIds, itemDef.ShowId)
          GetInst("UIManager"):Open("ShopGain", {
            gainType = 4,
            id = {
              itemDef.ShowId
            }
          })
        end
      end
      local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds)
      local ownedData = {}
      for i = 1, #customSkinDef do
        local aOwnedData = {
          AuthorUin = customSkinDef[i].Uin,
          ModelID = customSkinDef[i].ModelID,
          Part = customSkinDef[i].Part,
          ExpireTime = -1
        }
        table.insert(ownedData, aOwnedData)
      end
      GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ownedData)
      self:RefreshShop()
    else
      self:ShowMsg(ret.msg)
    end
  end)
end

function MiNiMusicFestivalCtrl:ShopListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local index = idx
  local n5 = item:getChild("n5")
  local icon = item:getChild("n0")
  local data = GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods[idx + 2]
  item:getChild("n13").itemId = data.items[1].id
  print(" data ", data)
  local tex = MiniuiGetItemIconTexture(data.items[1].id)
  icon:setTexture(tex)
  local price = data.price
  local numLabel = item:getChild("n4")
  numLabel:setText(price)
  local itemDef = ItemDefCsv:get(data.items[1].id)
  local title = item:getChild("n9")
  if itemDef then
    local txt = itemDef.Name
    local len = Utf8StringLen(itemDef.Name)
    if 7 < len then
      txt = Utf8StringSub(itemDef.Name, 6) .. "..."
    end
    title:setText(txt)
  end
  local buyBtn = item:getChild("n5")
  local itemNum = item:getChild("n11")
  self:RemoveListener(buyBtn)
  itemNum:setText("x" .. data.items[1].num)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(buyBtn, UIEventType_Click, function(obj, context)
    local param = {}
    param.item_id = idx + 2
    param.item_num = 1
    GetInst("MiNiMusicFestivalDataMgr"):exchangeStoreTask(param, function(ret)
      if ret.ret == 0 then
        ShowGameTips("\232\180\173\228\185\176\230\136\144\229\138\159")
        self:Refresh()
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {
            id = ret.msg.t_goods[1].id,
            num = ret.msg.t_goods[1].num
          }
        }, "")
      else
        self:ShowMsg(ret.msg)
      end
    end)
  end)
  buyBtn:setCustomData({
    key = tonumber(key)
  })
end

function MiNiMusicFestivalCtrl:RefreshShop()
  self.view:UpdateShopBg()
  self:CheckModel()
  self.view:UpdateShopList()
  self:CheckSkin()
  self:RefreshNum()
end

function MiNiMusicFestivalCtrl:CheckModel()
  local data = GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods[1]
  local partIds = {}
  for i, v in ipairs(data.items) do
    local itemDef = ItemDefCsv:get(v.id)
    if itemDef then
      table.insert(partIds, itemDef.ShowId)
    end
  end
  local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds)
  for i = 1, #customSkinDef do
    local param = {
      actorView = self.view:GetActorView(),
      id = customSkinDef[i].ModelID,
      body = self.view:GetActor(),
      isAsyn = true,
      asynInterval = 0.1,
      isUse = true
    }
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  end
end

function MiNiMusicFestivalCtrl:CheckSkin()
  if GetInst("MiNiMusicFestivalDataMgr"):HaveSkin() then
    self.view.widgets.shopRoot:getController("c1"):setSelectedIndex(1)
  else
    self.view.widgets.shopRoot:getController("c1"):setSelectedIndex(0)
  end
end

function MiNiMusicFestivalCtrl:ShopRootN14Click()
  threadpool:work(function()
    local seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
    if seatId then
      local seatInfo = {}
      seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
      seatInfo = seatInfo or self:GetDefaultSeatInfo(seatId)
      local data = GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods[1]
      local partIds = {}
      local itemsDef = {}
      for i, v in ipairs(data.items) do
        local itemDef = ItemDefCsv:get(v.id)
        if itemDef then
          table.insert(itemsDef, itemDef)
        end
      end
      for k, v in pairs(itemsDef) do
        local part = -1
        if v.ShowId then
          local ModelDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(v.ShowId))
          if ModelDef then
            part = ModelDef.Part
          end
        end
        if part ~= -1 then
          self:SetTryOnSkinPart(seatInfo, true, part, v.ShowId)
        end
      end
      local code = GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      if code == ErrorCode.OK then
        AccountManager:avatar_seat_use(seatId)
        JumpToShop()
        GetInst("UIManager"):GetCtrl("Shop"):TabBtnClicked(3)
        GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):TabBtnClicked(2)
        ShowGameTips("\231\169\191\230\136\180\230\136\144\229\138\159")
      end
    else
      JumpToShop()
      GetInst("UIManager"):GetCtrl("Shop"):TabBtnClicked(3)
      GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):TabBtnClicked(2)
      MessageBox(4, "\229\183\178\230\139\165\230\156\137\231\154\132\229\174\154\229\136\182\229\183\178\230\187\161,\232\175\183\229\136\160\233\153\164\228\184\141\233\156\128\232\166\129\231\154\132\229\174\154\229\136\182\232\163\133\230\137\174")
    end
  end)
end

function MiNiMusicFestivalCtrl:SetTryOnSkinPart(seatInfo, isTryOn, partType, partId)
  if isTryOn and partType then
    seatInfo.skin[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(seatInfo.skin) do
        local shieldTypes = loadstring("return " .. v.cfg.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              seatInfo.skin[k] = nil
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          seatInfo.skin[aShieldPartType] = nil
        end
      end
      seatInfo.skin[partType] = {
        cfg = partDef,
        skin = deep_copy_table(partDef.serverData)
      }
    end
  elseif partType and partId then
    seatInfo.skin[partType] = nil
  else
    seatInfo.skin = {}
  end
end

function MiNiMusicFestivalCtrl:GetDefaultSeatInfo(seatId, texture, noSkin)
  local defaultSeatInfo = {}
  defaultSeatInfo.scale = self.define.defaultSeatInfo.scale
  defaultSeatInfo.skin = not noSkin and self.define.defaultSeatInfo.skin or {}
  defaultSeatInfo.texture = self.define.defaultSeatInfo.texture
  defaultSeatInfo.seatid = seatId or self.define.defaultSeatInfo.seatid
  defaultSeatInfo.status = self.define.defaultSeatInfo.status
  defaultSeatInfo.name = self.define.defaultSeatInfo.name
  defaultSeatInfo.ts = self.define.defaultSeatInfo.ts
  return defaultSeatInfo
end

function MiNiMusicFestivalCtrl:XumengyuanMissionListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local title = item:getChild("n1")
  local itemNum = item:getChild("n4")
  local getBtn = item:getChild("n5")
  local gotoBtn = item:getChild("n7")
  local controller = item:getController("c1")
  local taskList = GetInst("MiNiMusicFestivalDataMgr"):GetMengYuanMissionList()
  local taskData = taskList[idx + 1]
  title:setText(taskData.name)
  itemNum:setText("x" .. taskData.bonus[1].num)
  self:RemoveListener(getBtn)
  self:RemoveListener(gotoBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(getBtn, UIEventType_Click, function(obj, context)
    GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.award_num
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {id = 12933, num = itemNum}
        }, "")
        self:RefreshXuMengYuan()
      else
        self:ShowMsg(ret.msg)
      end
    end, taskData.id, "music_xmy")
    local standby = {}
    standby.standby1 = taskData.id + 30
    standReportEvent("9805", "XUMY_CONCERT_TASK", "Lotterybutton", "click", standby)
  end)
  getBtn:setCustomData({
    key = tonumber(key)
  })
  if GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
    gotoBtn:setGrayed(false)
    gotoBtn:setTouchable(true)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
      self:BtnJoinXumengyuanClick()
    end)
    gotoBtn:setCustomData({
      key = tonumber(key)
    })
  else
    gotoBtn:setGrayed(true)
    gotoBtn:setTouchable(false)
  end
  local status = taskData.status or 1
  controller:setSelectedIndex(status)
end

function MiNiMusicFestivalCtrl:RefreshXuMengYuan()
  if not self.schedulerKey then
    self.lastTime = os.time()
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DoUpdate()
    end, 0.1, 864000000, nil, false)
  end
  local cntText = self.view.widgets.cntText
  self.view.widgets.xumengyuanMissionList:setNumItems(#GetInst("MiNiMusicFestivalDataMgr"):GetMengYuanMissionList())
  self.view:UpdateXuMengYuanBg()
  local controller = self.view.widgets.mengYuanRoot:getController("c1")
  local status = GetInst("MiNiMusicFestivalDataMgr"):GetMengYuanAppointmentStatus()
  if GetInst("MiNiMusicFestivalDataMgr"):GetActOpenTime(indexName.mengyuan) then
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(0)
  end
  local controller2 = self.view.widgets.appointmentRoot:getController("c1")
  if status == 0 then
    controller2:setSelectedIndex(0)
  elseif status == 1 then
    controller2:setSelectedIndex(1)
  else
    controller2:setSelectedIndex(2)
  end
  self:RefreshNum()
end

function MiNiMusicFestivalCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function MiNiMusicFestivalCtrl:BtnJoinXuemgnYuan1Click()
  self:BtnJoinXumengyuanClick()
end

function MiNiMusicFestivalCtrl:BtnJoinXumengyuanClick()
  if not GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
    ShowGameTips("\231\148\181\233\159\179\230\180\190\229\175\185\229\183\178\231\187\147\230\157\159")
    return
  end
  threadpool:work(function()
    GetInst("ActivityConcertMgrCls"):ReqJoinActivityRoom()
  end)
end

function MiNiMusicFestivalCtrl:BtnAppointmentClick()
  standReportEvent("9805", "XUMY_CONCERT", "Reservation", "click")
  local t = GetInst("MiNiMusicFestivalDataMgr").xumengyuanAppTime
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToMusicSubscribe"):setSignature("(Ljava/lang/String;)V"):addString(JSON:encode(t)):build():invokeStatic()
    end)
    return
  end
  if GetClientInfo():isPC() and GetClientInfo():GetAppId() ~= 999 then
    ShowGameTips("\230\137\139\230\156\186\229\188\128\229\144\175\233\162\132\231\186\166")
    return
  end
  if SdkManager.startToMusicSubscribe then
    SdkManager:startToMusicSubscribe(JSON:encode(t))
  end
  if GetClientInfo():GetAppId() == 999 then
    MiniMusicCanlenrCallback(1)
  end
end

function MiniMusicCanlenrCallback(param)
  if param == 0 then
    ShowGameTips("\229\134\153\229\133\165\230\143\144\233\134\146\229\164\177\232\180\165")
    return
  end
  local param = {}
  param.event = 27
  param.count = 1
  param.festival_type = "music_xmy_appoint"
  GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param, function(ret)
    if ret.ret == 0 then
    else
      self:ShowMsg(ret.msg)
    end
    GetInst("MiniUIManager"):GetCtrl("MiNiMusicFestival"):RefreshXuMengYuan()
  end)
end

function MiNiMusicFestivalCtrl:BtnGetAppointPrizeClick()
  GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
    if ret.ret == 0 then
      local itemNum = ret.msg.award_num
      SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
        {id = 12933, num = itemNum}
      }, "")
      self:RefreshXuMengYuan()
    else
      self:ShowMsg(ret.msg)
    end
  end, 1, "music_xmy_appoint")
  standReportEvent("9805", "XUMY_CONCERT", "Lotterybutton", "click")
end

function MiNiMusicFestivalCtrl:RefreshAiQiYi()
  local controller = self.view.widgets.aiQiYiRoot:getController("c1")
  self.view:UpdateAiQiYiBg()
  local status = GetInst("MiNiMusicFestivalDataMgr"):GetAiQiYiOpenStatus()
  if status == 1 then
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(0)
  end
  self.view.widgets.aiqiyiMissionList:setNumItems(#GetInst("MiNiMusicFestivalDataMgr"):GetAiQiYiMissionList())
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("MiNiMusicFestivalDataMgr").aiqiyiMapId)
  self:RefreshNum()
end

function MiNiMusicFestivalCtrl:AiqiyiMissionListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local title = item:getChild("n2")
  local itemNum = item:getChild("n1")
  local getBtn = item:getChild("n6")
  local gotoBtn = item:getChild("n3")
  local controller = item:getController("c1")
  local taskList = GetInst("MiNiMusicFestivalDataMgr"):GetAiQiYiMissionList()
  print("taskList ", taskList, idx)
  local taskData = taskList[idx + 1]
  title:setText(taskData.name)
  itemNum:setText("x" .. taskData.bonus[1].num)
  self:RemoveListener(getBtn)
  self:RemoveListener(gotoBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(getBtn, UIEventType_Click, function(obj, context)
    GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.award_num
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {id = 12933, num = itemNum}
        }, "")
        self:RefreshAiQiYi()
      else
        self:ShowMsg(ret.msg)
      end
    end, taskData.id, "music_iqy")
    local standby = {}
    standby.standby1 = taskData.id + 20
    standReportEvent("9805", "QIY_CONCERT_TASK", "Lotterybutton", "click", standby)
  end)
  getBtn:setCustomData({
    key = tonumber(key)
  })
  key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
    threadpool:work(function()
      local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("MiNiMusicFestivalDataMgr").aiqiyiMapId)
      if not ret then
        ShowGameTips(tips or GetS(35888))
      end
    end)
  end)
  gotoBtn:setCustomData({
    key = tonumber(key)
  })
  local status = taskData.status or 1
  controller:setSelectedIndex(status)
end

function MiNiMusicFestivalCtrl:BtnJoinAiQiYIClick()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("MiNiMusicFestivalDataMgr").aiqiyiMapId)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    end
  end)
end

function MiNiMusicFestivalCtrl:ChangeController(index)
  self.curIndex = index
  if index == 0 then
    standReportEvent("9805", "FESTIVAL", "Festivalpage", "view")
    self:RefreshMusic()
  elseif index == indexName.mengyuan then
    standReportEvent("9805", "XUMY_CONCERT", "Xumypage", "view")
    self:RefreshXuMengYuan()
  elseif index == 1 then
    standReportEvent("9805", "QIY_CONCERT", "Qiypage", "view")
    self:RefreshAiQiYi()
  elseif index == 3 then
    self:RefreshMusicMap()
  elseif index == 4 then
    self:RefreshShop()
  end
end

function MiNiMusicFestivalCtrl:ShowMsg(msg)
  if msg == "note num is not enough" then
    ShowGameTips("\233\159\179\231\172\166\228\184\141\232\182\179\227\128\129\229\191\171\229\142\187\229\143\130\229\138\160\230\180\187\229\138\168\229\144\167")
  else
    ShowGameTips(msg)
  end
end

function MiNiMusicFestivalCtrl:onRemove()
  self.view:detach()
end

function MiNiMusicFestivalCtrl:RefreshMusicMap()
  self.view:UpdateMusicMapBg()
  local c2 = self.view.widgets.musicMapRoot:getController("c2")
  if GetInst("MiNiMusicFestivalDataMgr"):GetActOpenTime(3) then
    c2:setSelectedIndex(0)
    self.view.widgets.btnMusicMapTaskGoto:setGrayed(false)
    self.view.widgets.btnMusicMapTaskGoto:setTouchable(true)
  else
    c2:setSelectedIndex(1)
    self.view.widgets.btnMusicMapTaskGoto:setGrayed(true)
    self.view.widgets.btnMusicMapTaskGoto:setTouchable(false)
  end
  local mission = GetInst("MiNiMusicFestivalDataMgr").musicMapMission[1]
  print(" MiNiMusicFestivalCtrl:RefreshMusicMap mission", mission)
  local c1 = self.view.widgets.musicMapRoot:getController("c1")
  c1:setSelectedIndex(mission.status or 0)
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("MiNiMusicFestivalDataMgr").musicMapMapId)
  self.view.widgets.musicMaptaskName:setText(mission.name)
  self.view.widgets.musicMapItemNum:setText("x" .. mission.bonus[1].num)
end

function MiNiMusicFestivalCtrl:BtnMusicMapTaskGotoClick()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("MiNiMusicFestivalDataMgr").musicMapMapId)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    end
  end)
end

function MiNiMusicFestivalCtrl:BtnMusicMapTaskGetClick()
  local musicList = GetInst("MiNiMusicFestivalDataMgr").musicMapMission
  local firstTask = musicList[1]
  if firstTask.status == 1 then
    GetInst("MiNiMusicFestivalDataMgr"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.award_num
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {id = 12933, num = itemNum}
        }, "")
        self:RefreshNum()
        self:RefreshMusicMap()
      else
        self:ShowMsg(ret.msg)
      end
    end, firstTask.id, "music_selected_map")
  end
end

function MiNiMusicFestivalCtrl:BtnMusicMapGotoClick()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("MiNiMusicFestivalDataMgr").musicMapMapId)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    end
  end)
end
