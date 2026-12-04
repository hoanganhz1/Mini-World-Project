local pixelmapView = ClassEx("pixelmapView", ClassList.UIBaseView)
pixelmapView.__private = {}
local __private = pixelmapView.__private

function pixelmapView:Create(param)
  return ClassList.pixelmapView.new(param)
end

function pixelmapView:Init(param)
  self.super:Init(param)
  self.root = param.root
  self.root:SetFrameLevel(11)
  self.root:SetFrameStrata(FS_MEDIUM)
  __private.getHandle(self)
  __private.makeFullScreen(self)
end

function __private:getHandle()
  self.mm_map_window = self.root:getChild("map_window")
  self.mm_map_follow = self.root:getChild("map_follow")
  self.mm_loader_map = self.root:getChild("loader_map")
  self.mm_forTouch = self.root:getChild("forTouch")
  self.mm_mask = self.mm_loader_map:getChildByPath("map_mask")
  self.mm_window = self.mm_loader_map:getChildByPath("map_mask.window")
  self.mm_right = self.mm_loader_map:getChildByPath("map_mask.right")
  self.mm_top = self.mm_loader_map:getChildByPath("map_mask.top")
  self.mm_bottom = self.mm_loader_map:getChildByPath("map_mask.bottom")
  self.mm_left = self.mm_loader_map:getChildByPath("map_mask.left")
  self.mm_Slider1 = self.root:getChild("Slider1")
  self.mm_position = self.root:getChild("position")
  self.mm_pointNum = self.root:getChild("title_point")
  self.mm_r_title_day = self.root:getChild("r_title_day")
  self.mm_title_time = self.root:getChild("title_time")
  self.mm_Btn_3dMap = self.root:getChild("Btn_3dMap")
end

function __private:makeFullScreen()
  self.mm_window:addRelation(self.mm_map_window, Left_Left_RelationType, true)
  self.mm_window:addRelation(self.mm_map_window, Top_Top_RelationType, true)
  self.mm_window:addRelation(self.mm_map_window, Size_RelationType, true)
  self.mm_map_follow:addRelation(self.mm_map_window, Left_Left_RelationType, true)
  self.mm_map_follow:addRelation(self.mm_map_window, Top_Top_RelationType, true)
  self.mm_map_follow:addRelation(self.mm_map_window, Size_RelationType, true)
  local nodes = {
    self.root,
    self.mm_loader_map,
    self.mm_mask,
    self.mm_forTouch
  }
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  for k, node in pairs(nodes) do
    node:makeFullScreen()
    node:addRelation(scence, Size_RelationType)
  end
end
