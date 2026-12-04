local PluginChooseOriginalDlgView = Class("PluginChooseOriginalDlgView", ClassList.UIBaseView)

function PluginChooseOriginalDlgView:Create(param)
  return ClassList.PluginChooseOriginalDlgView.new(param)
end

function PluginChooseOriginalDlgView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(3000)
    self.widgets = {}
    self.widgets.mainFrame = self.root:getChild("mainFrame")
    if self.widgets.mainFrame then
      self.widgets.frameHead = self.widgets.mainFrame:getChild("frameHead")
      if self.widgets.frameHead then
        self.widgets.title = self.widgets.frameHead:getChild("lbl_title")
        self.widgets.closeBtn = self.widgets.frameHead:getChild("btn_close")
      end
      self.widgets.tabList = self.widgets.mainFrame:getChild("list_tab")
      self.widgets.pluginList = self.widgets.mainFrame:getChild("list_plugin")
      if self.widgets.pluginList then
        self.widgets.pluginList:setVirtual()
      end
      self.widgets.sureBtn = self.widgets.mainFrame:getChild("btn_sure")
      self.widgets.tickBtn = self.widgets.mainFrame:getChild("btn_tick")
      self.widgets.replaceFrame = self.widgets.mainFrame:getChild("replaceFrame")
      if self.widgets.replaceFrame then
        self.widgets.replaceBlockList = self.widgets.replaceFrame:getChild("replaceBlockList")
      end
      self.widgets.emptyTips = self.widgets.mainFrame:getChild("emptyTips")
    end
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function PluginChooseOriginalDlgView:SetFrameStrataAndLevel(param)
  if param.FrameStrata and param.FrameLevel then
    self.root:SetFrameStrata(param.FrameStrata)
    self.root:SetFrameLevel(param.FrameLevel)
  end
end
