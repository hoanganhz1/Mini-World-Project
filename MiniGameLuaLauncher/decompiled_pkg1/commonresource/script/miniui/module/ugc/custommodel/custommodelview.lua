local CustomModelView = Class("CustomModelView", ClassList.UIBaseView)

function CustomModelView:Create(param)
  return ClassList.CustomModelView.new(param)
end

function CustomModelView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(3000)
    self.widgets = {}
    self.widgets.content = self.root:getChild("content")
    if self.widgets.content then
      self.widgets.frameHead = self.widgets.content:getChild("head")
      if self.widgets.frameHead then
        self.widgets.closeBtn = self.widgets.frameHead:getChild("btn_close")
      end
      self.widgets.pluginList = self.widgets.content:getChild("list_plugin")
      self.widgets.tabList = self.widgets.content:getChild("list_leftTab")
      self.widgets.makeBtn = self.widgets.content:getChild("btn_sure")
      self.widgets.inputItem = self.widgets.content:getChild("inputItem")
      self.widgets.outputItem = self.widgets.content:getChild("outputItem")
      self.widgets.inputName = self.widgets.content:getChild("nameInputText")
      self.widgets.inputDesc = self.widgets.content:getChild("descInputText")
    end
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function CustomModelView:SetFrameStrataAndLevel(param)
  if param.FrameStrata and param.FrameLevel then
    self.root:SetFrameStrata(param.FrameStrata)
    self.root:SetFrameLevel(param.FrameLevel)
  end
end
