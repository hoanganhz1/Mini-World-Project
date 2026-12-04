local MaterialLibMaterialCtrl = Class("MaterialLibMaterialCtrl", ClassList.UIBaseCtrl)

function MaterialLibMaterialCtrl:Create(param)
  return ClassList.MaterialLibMaterialCtrl.new(param)
end

function MaterialLibMaterialCtrl:Init(param)
  self.buyingMaterialMod = nil
  self.mMeteralLoadState = {}
  self.Material_Mods_Max = 20
  self.SingleArchiveHeight = 138
end

function MaterialLibMaterialCtrl:Start()
  local realWidth = getglobal("MaterialLibMaterial"):GetRealWidth2()
  local MaterialsPlane = getglobal("MaterialLibMaterialMaterialsPlane")
  MaterialsPlane:SetWidth(realWidth)
  for i = 1, self.Material_Mods_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("MaterialLibMaterialMaterialsEntry" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "MaterialLibMaterialMaterialsPlane", "top", -3, (i - 1) * self.SingleArchiveHeight)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "MaterialLibMaterialMaterialsPlane", "top", 3, (i - 1) * self.SingleArchiveHeight)
      end
    end
  end
end

function MaterialLibMaterialCtrl:Refresh()
end

function MaterialLibMaterialCtrl:Reset()
end

function MaterialLibMaterialCtrl:OnShow()
  standReportEvent("5", "MINI_CREATIONCENTER_MATERIAL_1", "-", "view")
  ReqMaterialMods()
  self:SetSlidingDealMsg(true)
end

function MaterialLibMaterialCtrl:OnHide()
  self:SetSlidingDealMsg(false)
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function MaterialLibMaterialCtrl:SetSlidingDealMsg(isDeal)
  getglobal("MaterialLibMaterialMaterials"):setDealMsg(isDeal)
end

function MaterialLibMaterialCtrl:UpdateMaterialMods()
  Log("MaterialLibMaterialCtrl:UpdateMaterialMods")
  for i = 1, self.Material_Mods_Max do
    local ui = getglobal("MaterialLibMaterialMaterialsEntry" .. i)
    if i <= #mapservice.materialmods then
      local mod = mapservice.materialmods[i]
      Log(mod.uuid)
      ui:Show()
      UpdateSingleMod(ui, mod)
    else
      ui:Hide()
      UpdateSingleMod(ui, nil)
    end
  end
  local plane = getglobal("MaterialLibMaterialMaterialsPlane")
  local totalHeight = math.ceil(#mapservice.materialmods / 2) * self.SingleArchiveHeight + 16
  local height = getglobal("MaterialLibMaterialMaterials"):GetRealHeight()
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight)
end

function MaterialLibMaterialCtrl:FuncBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local mod = mapservice.materialmods[index]
  local userdata = {
    _mod = mod,
    _btnUI = this:GetName()
  }
  local standby1
  if mod.cost_item_id == 10000 then
    standby1 = 1
  elseif mod.cost_item_id == 10002 then
    standby1 = 2
  end
  if ns_data.mod_unlock_list and ns_data.mod_unlock_list[mod.uuid] then
    Miniworks_DownLoadMeteralPack(mod, this:GetName())
    standReportEvent("5", "MINI_CREATIONCENTER_MATERIAL_1", "Use", "click", {standby1 = standby1})
  else
    standReportEvent("5", "MINI_CREATIONCENTER_MATERIAL_1", "Purchase", "click", {standby1 = standby1})
    ReqGetMaterialModUnlocked(mod.uuid, function(hasunlocked, userdata)
      local mod = userdata._mod
      local btnUI = userdata._btnUI
      Log("material mod " .. mod.uuid .. "  hasunlocked=" .. tostring(hasunlocked))
      if hasunlocked then
        if not ns_data.mod_unlock_list then
          ns_data.mod_unlock_list = {}
        end
        ns_data.mod_unlock_list[mod.uuid] = true
        Miniworks_DownLoadMeteralPack(mod, btnUI)
      else
        AskBuyMaterialMod(mod)
      end
    end, userdata)
  end
end

function MaterialLibMaterialCtrl:ModTemplate_OnClick()
  local index = this:GetClientID()
  local mod = mapservice.materialmods[index]
  SetMaterialInfoFrame(mod)
  if getglobal("MaterialInfoFrame"):IsShown() then
    self:SetSlidingDealMsg(false)
  end
end
