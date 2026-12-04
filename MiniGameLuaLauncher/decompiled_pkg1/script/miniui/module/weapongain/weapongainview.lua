local weaponGainView = Class("weaponGainView", ClassList.UIBaseView)

function weaponGainView:Create(param)
  return ClassList.weaponGainView.new(param)
end

function weaponGainView:Init(param)
  self.super:Init(param)
end

function weaponGainView:InitView()
end

function weaponGainView:UpdataActorAngle()
  local comp = self.root:getChild("center"):getChild("model")
  if not comp.getOrInitModelView then
    return
  end
  local view = comp:getOrInitModelView()
  if view then
    local angle = view:getRotateAngle() - 1
    view:setRotateAngle(angle)
  end
end

function weaponGainView:UpdateView(weaponDef)
  if weaponDef then
    local title = self.root:getChild("bg_title"):getChild("name")
    title:setText(GetS(120224, weaponDef.Name))
    local title2 = self.root:getChild("center"):getChild("name")
    title2:setText(weaponDef.Name)
    local comp = self.root:getChild("center"):getChild("model")
    if not comp.getOrInitModelView then
      return
    end
    local zipPath = string.format("data/http/weapon/2000_%d.zip", weaponDef.SkinID)
    local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
    local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
    local resPath = string.format("2000_%d/%d.ent", weaponDef.SkinID, weaponDef.SkinID)
    if not gFunc_isStdioFileExist(zipPath) then
      GetInst("ShopService"):DownloadWeaponResAsRequired({
        string.format("2000_%d", weaponDef.SkinID)
      }, function()
        if not self.root or tolua.isnull(self.root) then
          return
        end
        self:UpdateView(weaponDef)
      end)
      return
    end
    local player = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key3")
    local view = comp:getOrInitModelView()
    if player and view then
      if weaponDef.Level == 0 then
        weaponDef.Level = 1
      end
      self.define.weaponQualitylv = weaponDef.Level
      view:addBackgroundEffect(self.define.weaponQualityEffect[weaponDef.Level], 0, 90, 110)
      local weaponViewDef = self.define.weaponView
      view:attachActorBody(player)
      player:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
      view:setCameraWidthFov(weaponViewDef.cameraWidthFov)
      view:setCameraLookAt(weaponViewDef.cameraLookAt[1], weaponViewDef.cameraLookAt[2], weaponViewDef.cameraLookAt[3], weaponViewDef.cameraLookAt[4], weaponViewDef.cameraLookAt[5], weaponViewDef.cameraLookAt[6])
      view:setActorPosition(weaponViewDef.actorPosition[1], weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
      view:setRotateAngle(weaponViewDef.actorRotateAngle)
      local modleScale = weaponDef.Resize
      if weaponDef.Resize and weaponDef.Resize == 0 then
        modleScale = weaponViewDef.actorScale
      end
      player:setScale(modleScale * 0.6)
    end
  end
end

function weaponGainView:DetachActorBody()
  local comp = self.root:getChild("center"):getChild("model")
  if not comp.getOrInitModelView then
    return
  end
  local view = comp:getOrInitModelView()
  if view then
    local body = view:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      view:deleteBackgroundEffect(self.define.weaponQualityEffect[self.define.weaponQualitylv])
      view:detachActorBody(body)
    end
  end
end

return weaponGainView
