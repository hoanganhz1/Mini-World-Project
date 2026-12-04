local weaponGainCtrl = Class("weaponGainCtrl", ClassList.UIBaseCtrl)

function weaponGainCtrl:Create(param)
  return ClassList.weaponGainCtrl.new(param)
end

function weaponGainCtrl:Init(param)
  self.super:Init(param)
  self.define.weaponQualityEffect = {
    "particles/shop_unlock_01.ent",
    "particles/shop_unlock_02.ent",
    "particles/shop_unlock_03.ent",
    "particles/shop_unlock_04.ent"
  }
  self.define.weaponView = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0,
    view_radius = 5000,
    start_pos = {x = 0, y = 0},
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      90,
      -180
    },
    actorRotateAngle = 155,
    actorScale = 1
  }
  self.define.weaponQualitylv = 0
end

function weaponGainCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function weaponGainCtrl:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(5001)
  self:registerScheduler()
  self.super:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam().weaponDef)
  GetMusicManager():PlaySound2D("sounds/ui/info/shop_unlock.ogg", 1)
end

function weaponGainCtrl:Reset()
  self.super:Reset()
  self:unRegisterScheduler()
  self.view:DetachActorBody()
  self.define.weaponQualitylv = 0
end

function weaponGainCtrl:FGUIHandleEvent(eventName)
end

function weaponGainCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
    self.view:UpdataActorAngle()
  end, 0, -1, 0, false)
end

function weaponGainCtrl:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function weaponGainCtrl:Btn_okClick()
  GetInst("MiniUIManager"):CloseUI("weaponGainAutoGen")
  standReportEvent("22", "SHOP_GUN_END", "FixButton", "click")
end

function weaponGainCtrl:Btn_shareClick()
  GetInst("MiniUIManager"):CloseUI("weaponGainAutoGen")
  local param = self.model:GetIncomingParam()
  if param then
    local skinid = param.weaponDef.SkinID or 0
    local desc = param.weaponDef.Desc or ""
    local name = param.weaponDef.Name or ""
    local quality = param.weaponDef.Level or 1
    local otherParam = {
      viewCfg = self.define.weaponView,
      defCfg = param.weaponDef
    }
    GetInst("UIManager"):GetCtrl("Shop"):PopShareView({
      shareType = "weapon",
      model = skinid,
      index = skinid,
      weaponDesc = desc,
      weaponName = name,
      weaponQuality = quality,
      weaponOther = otherParam
    })
  end
  standReportEvent("22", "SHOP_GUN_END", "ShareButton", "click")
end

return weaponGainCtrl
