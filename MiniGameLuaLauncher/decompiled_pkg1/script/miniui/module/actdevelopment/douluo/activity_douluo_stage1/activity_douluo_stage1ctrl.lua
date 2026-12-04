local activity_douluo_stage1Ctrl = Class("activity_douluo_stage1Ctrl", ClassList.UIBaseCtrl)

function activity_douluo_stage1Ctrl:Create(param)
  return ClassList.activity_douluo_stage1Ctrl.new(param)
end

function activity_douluo_stage1Ctrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage1Ctrl:Start()
  self.super:Start()
  self.define = {hotest = 1, coldest = 2}
  self.view:InitView()
end

function activity_douluo_stage1Ctrl:Refresh()
  self.super:Refresh()
  self.view:RefreshBg()
  local maps = GetInst("ActivityDouluoManager").config_stage[1].map
  GetInst("RoomService"):ReqMapSupportQuickupRent(maps[1].mapID)
  GetInst("RoomService"):ReqMapSupportQuickupRent(maps[2].mapID)
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg then
    self:RefreshView()
  else
    self:ActivityReqMainDatas()
  end
  self.view.widgets.title_level1:setText(GetS(103369, maps[1].level_limit[1], maps[1].level_limit[2]))
  self.view.widgets.title_level2:setText(GetS(103369, maps[2].level_limit[1], maps[2].level_limit[2]))
  standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "-", "view")
end

function activity_douluo_stage1Ctrl:RefreshView()
  local maps = GetInst("ActivityDouluoManager").config_stage[1].map
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  self.view.widgets.coin:setText(mainMsg.exchange_num)
  local level = mainMsg.level_info.level
  if level >= maps[2].level_limit[1] then
    self.view.controller_c1:setSelectedIndex(1)
  else
    self.view.controller_c1:setSelectedIndex(0)
  end
end

function activity_douluo_stage1Ctrl:ActivityReqMainDatas()
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  local param = {
    role_module = tostring(module) .. "_" .. skinId,
    role_name = AccountManager:getNickName()
  }
  GetInst("ActivityDouluoService"):ReqMainDatas(param, function()
    if GetInst("MiniUIManager"):IsShown("activity_douluo_stage1") then
      self:RefreshView()
    end
  end)
end

function activity_douluo_stage1Ctrl:Reset()
  self.super:Reset()
  if GetInst("MiniUIManager"):GetCtrl("activity_douluo_main") and GetInst("ActivityDouluoManager").needReq then
    GetInst("MiniUIManager"):GetCtrl("activity_douluo_main"):ActivityReqMainDatas()
    GetInst("ActivityDouluoManager").needReq = false
  end
end

function activity_douluo_stage1Ctrl:FGUIHandleEvent(eventName)
end

function activity_douluo_stage1Ctrl:Btn_videoClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "VideoButton", "click")
  GetInst("ActivityDouluoManager"):OpenVideo(1)
end

function activity_douluo_stage1Ctrl:Btn_hotestClick(obj, context)
  self.seleted = self.define.hotest
  self:toGame()
  standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "30GoButton", "click")
end

function activity_douluo_stage1Ctrl:Btn_coldestClick(obj, context)
  self.seleted = self.define.coldest
  self:toGame()
  standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "60GoButton", "click")
end

function activity_douluo_stage1Ctrl:toGame(obj, context)
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg and self.seleted == self.define.coldest and mainMsg.level_info.level < 25 then
    ShowGameTipsWithoutFilter(GetS(103430, 25))
    return
  end
  local mapArr = GetInst("ActivityDouluoManager").config_stage[1].map
  threadpool:work(function()
    ReqMapInfo({
      mapArr[self.seleted].mapID
    }, function(maps)
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("MiniUIManager"):CloseUI("activity_douluo_stage1AutoGen", true)
          GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
          GetInst("ActivityDouluoManager"):SetBackUI(301)
        end
      end)
    end)
  end)
end

function activity_douluo_stage1Ctrl:Btn_shopClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenShop()
end

function activity_douluo_stage1Ctrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage1AutoGen", true)
end
