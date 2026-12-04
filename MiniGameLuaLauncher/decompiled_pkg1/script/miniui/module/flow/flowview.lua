local flowView = Class("flowView", ClassList.UIBaseView)

function flowView:Create(param)
  return ClassList.flowView.new(param)
end

function flowView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(1701)
  end
end

function flowView:InitView()
  local cfg = ns_shop_config2.unlimited_data
  if cfg and check_apiid_ver_conditions(cfg) then
    self.root:getChild("btn_flow_unicom"):setVisible(true)
    self.root:getChild("tltle_unicom_open"):setVisible(false)
  else
    self.root:getChild("btn_flow_unicom"):setVisible(false)
    self.root:getChild("tltle_unicom_open"):setVisible(true)
  end
  local cfg = ns_shop_config2.unlimited_data_10086
  if cfg and check_apiid_ver_conditions(cfg) then
    self.root:getChild("btn_flow_mobile"):setVisible(true)
    self.root:getChild("tltle_mobile_open"):setVisible(false)
  else
    self.root:getChild("btn_flow_mobile"):setVisible(false)
    self.root:getChild("tltle_mobile_open"):setVisible(true)
  end
end

return flowView
