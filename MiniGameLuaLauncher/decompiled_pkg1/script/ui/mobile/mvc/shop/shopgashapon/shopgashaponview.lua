local ShopGashaponView = Class("ShopGashaponView", ClassList.UIBaseView)

function ShopGashaponView:Create(param)
  return ClassList.ShopGashaponView.new(param)
end

function ShopGashaponView:Init()
  self.ShopGashaponLeftRoleView = getglobal("ShopGashaponLeftRoleView")
  self.bgEffect = getglobal("ShopGashaponEffect")
  local path = "particles/ui_choukaji.ent"
  if gFunc_isFileExist(path) then
    self.bgEffect:addBackgroundEffect(path, 0, 0, 0)
  end
  getglobal("ShopGashaponMountBtnEffect"):SetUVAnimation(650, true)
  getglobal("ShopGashaponRoleBtnEffect"):SetUVAnimation(650, true)
end
