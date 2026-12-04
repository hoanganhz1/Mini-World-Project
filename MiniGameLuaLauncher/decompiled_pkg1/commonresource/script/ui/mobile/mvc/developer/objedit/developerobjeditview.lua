local DeveloperObjEditView = Class("DeveloperObjEditView", ClassList.UIBaseView)

function DeveloperObjEditView:Create(param)
  return ClassList.DeveloperObjEditView.new(param)
end

function DeveloperObjEditView:Init()
  self.nameText = getglobal("DeveloperObjEditLeftName")
  self.iconImage = getglobal("DeveloperObjEditLeftIcon")
  self.propertyBtn = getglobal("DeveloperObjEditLeftPropertyBtn")
  self.addTriggerBtn = getglobal("DeveloperObjEditLeftAddTriggerBtn")
  self.addScriptBtn = getglobal("DeveloperObjEditLeftAddScriptBtn")
  self.infoname = {}
  for i = 1, 15 do
    self.infoname[i] = getglobal("DeveloperObjEditRightInfo" .. i .. "Font")
  end
  self.plane = getglobal("DeveloperObjEditRightBoxPlane")
end

function DeveloperObjEditView:UpdateLeftPanelInfo(info)
  if info then
    if info.name then
      self.nameText:SetText(info.name)
    end
    if info.objType == -1 and info.objId then
      SetItemIcon(self.iconImage, info.objId)
    end
    if info.objType > -1 and info.defId then
      local def = info.monsterdef
      if tonumber(def.ModelType) == 3 then
        local model = string.sub(def.Model, 2, string.len(def.Model))
        local args = FrameStack.cur()
        if args.isMapMod then
          AvatarSetIconByID(def, self.iconImage)
        else
          AvatarSetIconByIDEx(model, self.iconImage)
        end
      elseif tonumber(def.ModelType) == MONSTER_CUSTOM_MODEL then
        SetModelIcon(self.iconImage, def.Model, ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        SetModelIcon(self.iconImage, def.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(def.ModelType) == MONSTER_IMPORT_MODEL then
        SetModelIcon(self.iconImage, def.Model, IMPORT_ACTOR_MODEL)
      else
        SetActorIcon(self.iconImage, def.ID)
      end
    end
  end
end

function DeveloperObjEditView:ClearRightPanelInfo()
  for i = 1, 15 do
    self.infoname[i]:SetText("")
  end
end

function DeveloperObjEditView:UpdateRightPanelInfo(info)
  if info then
    local font_index = 1
    local type_index = 0
    if info.objType and 0 <= info.objType then
      type_index = 1
    end
    if info.objId then
      self.infoname[font_index]:SetText(self.define.infoDefine[type_index].idPrefix .. info.objId)
      font_index = font_index + 1
    end
    if info.defId then
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].defIDPrefix) .. ": " .. info.defId)
      font_index = font_index + 1
    end
    if info.objType then
      local typeSuffix = ""
      typeSuffix = self.define.typeDefine[info.objType + 2]
      local typeName = type(typeSuffix) == "number" and GetS(typeSuffix) or typeSuffix
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].typePrefix) .. ": " .. typeName)
      font_index = font_index + 1
    end
    if info.teamId then
      local teamSuffix = ""
      teamSuffix = self.define.teamDefine[info.teamId + 1]
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].teamPrefix) .. ": " .. GetS(teamSuffix))
      font_index = font_index + 1
    end
    if info.hp then
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].hpPrefix) .. ": " .. info.hp)
      font_index = font_index + 1
    end
    if info.monsterdef and info.showattack then
      if info.showattack then
        local atkpoint = 0
        if 0 <= info.monsterdef.AttackType and 2 >= info.monsterdef.AttackType then
          atkpoint = info.monsterdef.Attacks[info.monsterdef.AttackType]
        end
        self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].attack) .. ": " .. atkpoint)
        font_index = font_index + 1
        if info.attacktype > -1 then
          self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].attacktype) .. ": " .. GetS(self.define.attackType[info.attacktype]))
          font_index = font_index + 1
          self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].attackmode) .. ": " .. GetS(self.define.attackMode[info.attackmode]))
          font_index = font_index + 1
        end
      end
      if 0 < info.monsterdef.DropItem[0] then
        self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].isdrop) .. ": " .. GetS(self.define.drop[1]))
      else
        self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].isdrop) .. ": " .. GetS(self.define.drop[0]))
      end
      font_index = font_index + 1
    end
    if info.blockDef then
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].explodeAti) .. ": " .. info.blockDef.AntiExplode)
      font_index = font_index + 1
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].hardness) .. ": " .. info.blockDef.Hardness)
      font_index = font_index + 1
      local slipperness = info.blockDef.Slipperiness
      if slipperness % 1 ~= 0 then
        slipperness = string.format("%.1f", slipperness)
      end
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].slipperiness) .. ": " .. slipperness)
      font_index = font_index + 1
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].burnSpeed) .. ": " .. info.blockDef.BurnSpeed)
      font_index = font_index + 1
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].catchFire) .. ": " .. info.blockDef.CatchFire)
      font_index = font_index + 1
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].lightSrc) .. ": " .. info.blockDef.LightSrc)
      font_index = font_index + 1
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].moveCollide) .. ": " .. GetS(self.define.moveCollide[info.blockDef.MoveCollide]))
      font_index = font_index + 1
      local breakid = info.blockDef.Breakable and self.define.breakable[1] or self.define.breakable[0]
      self.infoname[font_index]:SetText(GetS(self.define.infoDefine[type_index].breakable) .. ": " .. GetS(breakid))
      font_index = font_index + 1
    end
    local height = (font_index - 1) * 45
    self.plane:SetSize(220, height)
  end
end

function DeveloperObjEditView:UpdateBtnState(info)
  if info then
    local def
    if info.objType == -1 then
      def = info.blockDef
    else
      def = info.monsterdef
    end
    if def and def.EditType and def.EditType ~= 0 then
      self.propertyBtn:Enable()
      self:GetChild("Normal", self.propertyBtn):SetGray(false)
      self:GetChild("PushedBG", self.propertyBtn):SetGray(false)
      self.addTriggerBtn:Enable()
      self:GetChild("Normal", self.addTriggerBtn):SetGray(false)
      self:GetChild("PushedBG", self.addTriggerBtn):SetGray(false)
      self.addScriptBtn:Enable()
      self:GetChild("Normal", self.addScriptBtn):SetGray(false)
      self:GetChild("PushedBG", self.addScriptBtn):SetGray(false)
    else
      self:GetChild("Normal", self.propertyBtn):SetGray(true)
      self:GetChild("PushedBG", self.propertyBtn):SetGray(true)
      self:GetChild("Normal", self.addTriggerBtn):SetGray(true)
      self:GetChild("PushedBG", self.addTriggerBtn):SetGray(true)
      self:GetChild("Normal", self.addScriptBtn):SetGray(true)
      self:GetChild("PushedBG", self.addScriptBtn):SetGray(true)
    end
  end
end
