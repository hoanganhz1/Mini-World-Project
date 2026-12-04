local HpBarFrameAutoGen = Class("HpBarFrameAutoGen", ClassList.MiniUICommonNodeClass)
local HpBarFrameCtrl, HpBarFrameModel, HpBarFrameView = GetInst("MiniUIManager"):GetMVC("HpBarFrameAutoGen")

function HpBarFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("HpBarFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl.view.root:SetFrameLevel(-50)
  self.ctrl:SetMax()
  self.ctrl:setHp(self.ctrl:GetCurHp())
  self.ctrl:setHu(self.ctrl:GetCurHu())
  self.ctrl:setSt(self.ctrl:GetCurSt())
  self.ctrl.view.widgets.armor:setValue(self.ctrl:GetCurArmor())
  self.ctrl.view.widgets.perseverance:setValue(self.ctrl:GetCurPer())
  self.ctrl.view.widgets.HpBarFlow:setValue(self.ctrl:GetCurHp())
  self.ctrl.view.widgets.HuBarFlow:setValue(self.ctrl:GetCurHu())
  self.ctrl.view.widgets.StBarFlow:setValue(self.ctrl:GetCurSt())
  self.ctrl:ShowHp(false)
  self.ctrl:ShowHu(false)
  self.ctrl:ShowSt(false)
  self.ctrl:ShowArmor(false)
  self.ctrl:ShowPer(false)
  self.ctrl.RealHp = self.ctrl:GetCurHp()
  self.ctrl.RealHu = self.ctrl:GetCurHu()
  self.ctrl.RealSt = self.ctrl:GetCurSt()
  self.ctrl.RealArmor = self.ctrl:GetCurArmor()
  self.ctrl.RealPer = self.ctrl:GetCurPer()
  self.ctrl.m_timer = nil
  self.firstInit = 0
  
  local function _Update()
    if not self then
      return
    end
    if isAbroadEvn() and tolua.isnull(self.ctrl.view.widgets.HpBarFlow) then
      return
    end
    self.ctrl:OnUpdateD()
  end
  
  self.ctrl.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, _Update, 0.2, -1, nil, false)
  
  local function FlowImage()
    if not MainPlayerAttrib then
      return
    end
    if isAbroadEvn() and tolua.isnull(self.ctrl.view.widgets.HpBarFlow) then
      return
    end
    local curHp = self.ctrl.view.widgets.HpBarFlow:getValue()
    if curHp == nil then
      return
    end
    if curHp ~= self.ctrl.RealHp then
      if math.abs(curHp - self.ctrl.RealHp) <= 0.05 * MainPlayerAttrib:getMaxHP() then
        self.ctrl.view.widgets.HpBarFlow:setValue(self.ctrl.RealHp)
      else
        local target = 0
        if self.ctrl.RealHp - curHp > 0 then
          target = 0.05 * MainPlayerAttrib:getMaxHP()
        else
          target = -0.05 * MainPlayerAttrib:getMaxHP()
        end
        target = target + curHp
        self.ctrl.view.widgets.HpBarFlow:setValue(target)
      end
    end
    local curHu = self.ctrl.view.widgets.HuBarFlow:getValue()
    if curHu == nil then
      return
    end
    if curHu ~= self.ctrl.RealHu then
      if math.abs(curHu - self.ctrl.RealHu) <= 0.05 * MainPlayerAttrib:getFoodMaxLevel() then
        self.ctrl.view.widgets.HuBarFlow:setValue(self.ctrl.RealHu)
      else
        local target = 0
        if 0 < self.ctrl.RealHu - curHu then
          target = 0.05 * MainPlayerAttrib:getFoodMaxLevel()
        else
          target = -0.05 * MainPlayerAttrib:getFoodMaxLevel()
        end
        target = target + curHu
        self.ctrl.view.widgets.HuBarFlow:setValue(target)
      end
    end
    local curSt = self.ctrl.view.widgets.StBarFlow:getValue()
    if curSt == nil then
      return
    end
    if curSt ~= self.ctrl.RealSt then
      if math.abs(curSt - self.ctrl.RealSt) <= 0.05 * MainPlayerAttrib:getMaxStrength() then
        self.ctrl.view.widgets.StBarFlow:setValue(self.ctrl.RealSt)
      else
        local target = 0
        if 0 < self.ctrl.RealSt - curSt then
          target = 0.05 * MainPlayerAttrib:getMaxStrength()
        else
          target = -0.05 * MainPlayerAttrib:getMaxStrength()
        end
        target = target + curSt
        self.ctrl.view.widgets.StBarFlow:setValue(target)
      end
    end
    local curArmor = self.ctrl.view.widgets.armor:getValue()
    if curArmor == nil then
      return
    end
    if curArmor ~= self.ctrl.RealArmor then
      if math.abs(curArmor - self.ctrl.RealArmor) <= 5 then
        self.ctrl.view.widgets.armor:setValue(self.ctrl.RealArmor)
      else
        local target = 0
        if 0 < self.ctrl.RealArmor - curArmor then
          target = 5
        else
          target = -5
        end
        target = target + curArmor
        self.ctrl.view.widgets.armor:setValue(target)
      end
    end
    local curPer = self.ctrl.view.widgets.perseverance:getValue()
    if curPer == nil then
      return
    end
    if curPer ~= self.ctrl.RealPer then
      if 5 >= math.abs(curPer - self.ctrl.RealPer) then
        self.ctrl.view.widgets.perseverance:setValue(self.ctrl.RealPer)
      else
        local target = 0
        if 0 < self.ctrl.RealPer - curPer then
          target = 5
        else
          target = -5
        end
        target = target + curPer
        self.ctrl.view.widgets.perseverance:setValue(target)
      end
    end
  end
  
  self.ctrl.m_timerFlow = GetInst("MiniUIScheduler"):regPrivate(self.root, FlowImage, 0.1, -1, nil, false)
end

function HpBarFrameAutoGen:onShow()
  self.ctrl:Refresh()
  if ClientCurGame and self.ctrl:GetCurHp() > 0 then
    ClientCurGame:setOperateUI(false)
  end
  self.ctrl.view.root:setPosition(12, 10)
  self.ctrl:setHp(self.ctrl:GetCurHp())
  self.ctrl:setHu(self.ctrl:GetCurHu())
  self.ctrl:setSt(self.ctrl:GetCurSt())
  self.ctrl:setArmor(self.ctrl:GetCurArmor())
  self.ctrl:setPer(self.ctrl:GetCurPer())
end

function HpBarFrameAutoGen:onHide()
  self.ctrl:Reset()
  self:_Unreg()
end

function HpBarFrameAutoGen:onRemove()
  self.ctrl:Remove()
  self:_Unreg()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function HpBarFrameAutoGen:_Unreg()
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer)
  self.ctrl.m_timer = nil
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timerFlow)
  self.ctrl.m_timerFlow = nil
end

function HpBarFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self.view.root:setPosition(12, 10)
  end)
end

function HpBarFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.Hp = self.root:getChildByPath("hpbar")
  self.widgets.Hu = self.root:getChildByPath("hubar")
  self.widgets.St = self.root:getChildByPath("stbar")
  self.widgets.HpText = self.root:getChildByPath("hpbar.lbl_HpText")
  self.widgets.HuText = self.root:getChildByPath("hubar.lbl_HuText")
  self.widgets.StText = self.root:getChildByPath("stbar.lbl_StText")
  self.widgets.armor = self.root:getChildByPath("hpbar.armor")
  self.widgets.perseverance = self.root:getChildByPath("stbar.per")
  self.widgets.HpBarFlow = self.root:getChildByPath("hpbar.progress.bar_Flow")
  self.widgets.HuBarFlow = self.root:getChildByPath("hubar.progress.bar_Flow")
  self.widgets.StBarFlow = self.root:getChildByPath("stbar.progress.bar_Flow")
end

function HpBarFrameCtrl:SetMax()
  if not MainPlayerAttrib then
    return
  end
  if tolua.isnull(self.view.root) then
    return
  end
  self.view.widgets.HpBarFlow:setMax(MainPlayerAttrib:getMaxHP())
  self.view.widgets.Hp:getChildByPath("progress"):setMax(MainPlayerAttrib:getMaxHP())
  self.view.widgets.HuBarFlow:setMax(MainPlayerAttrib:getFoodMaxLevel())
  self.view.widgets.Hu:getChildByPath("progress"):setMax(MainPlayerAttrib:getFoodMaxLevel())
  self.view.widgets.StBarFlow:setMax(MainPlayerAttrib:getMaxStrength())
  self.view.widgets.St:getChildByPath("progress"):setMax(MainPlayerAttrib:getMaxStrength())
end

function HpBarFrameCtrl:setHp(val)
  if val == nil then
    return
  end
  self:SetMax()
  self.view.widgets.Hp:getChildByPath("progress"):setValue(val)
  self.RealHp = val
  self.view.widgets.HpText:setText(val)
  local armor = self:GetCurArmor()
  if armor ~= 0 then
    self.view.widgets.HpText:setText(val .. "(+" .. armor .. ")")
  end
  if val == 0 then
    self.view.widgets.HpText:setText("")
  end
end

function HpBarFrameCtrl:setHu(val)
  if val == nil then
    return
  end
  self:SetMax()
  self.view.widgets.Hu:getChildByPath("progress"):setValue(val)
  self.RealHu = val
  local maxhu = self:getMaxHu()
  self.view.widgets.HuText:setText(val .. "/" .. maxhu)
  if val == 0 then
    self.view.widgets.HuText:setText("")
  end
end

function HpBarFrameCtrl:setSt(val)
  if val == nil then
    return
  end
  self:SetMax()
  self.view.widgets.St:getChildByPath("progress"):setValue(val)
  self.RealSt = val
  self.view.widgets.StText:setText(val)
  local per = self:GetCurPer()
  if per ~= 0 then
    self.view.widgets.StText:setText(val .. "(+" .. per .. ")")
  end
  if val == 0 then
    self.view.widgets.StText:setText("")
  end
end

function HpBarFrameCtrl:setArmor(val)
  if val == nil then
    return
  end
  self:SetMax()
  self.RealArmor = val
end

function HpBarFrameCtrl:setPer(val)
  if val == nil then
    return
  end
  self:SetMax()
  self.RealPer = val
end

function HpBarFrameCtrl:ShowHp(val)
  if val then
    local curHp = self:GetCurHp()
    if curHp == nil then
      return
    end
    self.view.widgets.HpBarFlow:setValue(curHp)
    self:setHp(curHp)
  end
  if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HPBAR) then
    self.view.widgets.Hp:setVisible(val)
  else
    self.view.widgets.Hp:setVisible(false)
  end
end

function HpBarFrameCtrl:IsHpShow()
  return self.view.widgets.Hp:isVisible()
end

function HpBarFrameCtrl:ShowHu(val)
  if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HUNGER) then
    self.view.widgets.Hu:setVisible(val)
  else
    self.view.widgets.Hu:setVisible(false)
  end
end

function HpBarFrameCtrl:IsHuShow()
  return self.view.widgets.Hu:isVisible()
end

function HpBarFrameCtrl:ShowSt(val)
  if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.HUNGER) then
    self.view.widgets.St:setVisible(val)
  else
    self.view.widgets.St:setVisible(false)
  end
end

function HpBarFrameCtrl:IsStShow()
  return self.view.widgets.St:isVisible()
end

function HpBarFrameCtrl:ShowArmor(val)
  self.view.widgets.armor:setVisible(val)
end

function HpBarFrameCtrl:ShowPer(val)
  self.view.widgets.perseverance:setVisible(val)
end

function HpBarFrameCtrl:OnUpdateD()
  self:setHp(self:GetCurHp())
  self:setHu(self:GetCurHu())
  self:setSt(self:GetCurSt())
  self:setArmor(self:GetCurArmor())
  self:setPer(self:GetCurPer())
end

function HpBarFrameCtrl:getMaxHu()
  if MainPlayerAttrib then
    return MainPlayerAttrib:getFoodMaxLevel()
  end
end

function HpBarFrameCtrl:GetCurHp()
  if MainPlayerAttrib then
    local hp = 0
    local curHp = MainPlayerAttrib:getHP()
    if curHp < 1 then
      hp = math.ceil(curHp)
    else
      hp = math.floor(curHp)
    end
    return hp
  end
end

function HpBarFrameCtrl:GetCurHu()
  if MainPlayerAttrib then
    local foodval = 0
    local curFoodval = MainPlayerAttrib:getFoodLevel()
    if curFoodval < 1 then
      foodval = math.ceil(curFoodval)
    else
      foodval = math.floor(curFoodval)
    end
    return foodval
  end
end

function HpBarFrameCtrl:GetCurSt()
  if MainPlayerAttrib then
    local st = 0
    local curSt = MainPlayerAttrib:getStrength()
    if curSt < 1 then
      st = math.ceil(curSt)
    else
      st = math.floor(curSt)
    end
    return st
  end
end

function HpBarFrameCtrl:GetCurArmor()
  if CurMainPlayer then
    local armor = 0
    local curArmor = CurMainPlayer:getArmor()
    if curArmor < 1 then
      armor = math.ceil(curArmor)
    else
      armor = math.floor(curArmor)
    end
    return armor
  end
end

function HpBarFrameCtrl:GetCurPer()
  if CurMainPlayer then
    local Perseverance = 0
    local curPerseverance = CurMainPlayer:getPerseverance()
    if curPerseverance < 1 then
      Perseverance = math.ceil(curPerseverance)
    else
      Perseverance = math.floor(curPerseverance)
    end
    return Perseverance
  end
end

function HpBarFrame_Check()
  if not GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("HpBarFrame", "miniui/miniworld/adventure/", "HpBarFrameAutoGen", {disableOperateUI = true})
  end
end

function HpBarFrame_ShowHpBar(val)
  if val then
    HpBarFrame_Check()
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):ShowHp(val)
    if LuaInterface and LuaInterface:shouldUseNewHpRule() then
      HpBarFrame_ShowArmorBar(val)
    else
      HpBarFrame_ShowArmorBar(false)
    end
  end
end

function HpBarFrame_IsHpBarShow()
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):IsHpShow()
  end
  return false
end

function HpBarFrame_ShowHuBar(val)
  if val then
    HpBarFrame_Check()
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):ShowHu(val)
  end
end

function HpBarFrame_IsHuBarShow()
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):IsHuShow()
  end
  return false
end

function HpBarFrame_ShowStBar(val)
  if val then
    HpBarFrame_Check()
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):ShowSt(val)
    if LuaInterface and LuaInterface:shouldUseNewHpRule() then
      HpBarFrame_ShowPerBar(val)
    else
      HpBarFrame_ShowPerBar(false)
    end
  end
end

function HpBarFrame_IsStBarShow()
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):IsStShow()
  end
  return false
end

function HpBarFrame_ShowArmorBar(val)
  if val then
    HpBarFrame_Check()
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):ShowArmor(val)
  end
end

function HpBarFrame_ShowPerBar(val)
  if val then
    HpBarFrame_Check()
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):ShowPer(val)
  end
end

function CheckHpBarShow()
  if not GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
    return false
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):GetHpShow()
  end
  return false
end

function CheckHuBarShow()
  if not GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
    return false
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):GetHuShow()
  end
  return false
end

function CheckStBarShow()
  if not GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen") then
    return false
  end
  if GetInst("MiniUIManager"):GetCtrl("HpBarFrame") then
    return GetInst("MiniUIManager"):GetCtrl("HpBarFrame"):GetStShow()
  end
  return false
end

function HpBarFrameCtrl:GetHpShow()
  return self.view.widgets.Hp:isVisible()
end

function HpBarFrameCtrl:GetHuShow()
  return self.view.widgets.Hu:isVisible()
end

function HpBarFrameCtrl:GetStShow()
  return self.view.widgets.St:isVisible()
end

function HpBarFrame_IsShown()
  local hpbarShownInfo = {}
  local allShow = GetInst("MiniUIManager"):IsShown("HpBarFrameAutoGen")
  local hpShow = CheckHpBarShow()
  local huShow = CheckHuBarShow()
  local stShow = CheckStBarShow()
  hpbarShownInfo.allShow = allShow
  hpbarShownInfo.hpShow = hpShow
  hpbarShownInfo.huShow = huShow
  hpbarShownInfo.stShow = stShow
  return hpbarShownInfo
end

function HpBarFrame_Shown(hpbarShownInfo)
  if hpbarShownInfo.allShow then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("HpBarFrame", "miniui/miniworld/adventure/", "HpBarFrameAutoGen", {disableOperateUI = true})
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("HpBarFrame")
  if ctrl then
    ctrl.view.widgets.Hp:setVisible(hpbarShownInfo.hpShow)
    ctrl.view.widgets.Hu:setVisible(hpbarShownInfo.huShow)
    ctrl.view.widgets.St:setVisible(hpbarShownInfo.stShow)
  end
end
