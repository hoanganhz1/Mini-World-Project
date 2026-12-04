local VarlibPreviewView = Class("VarlibPreviewView", ClassList.UIBaseView)

function VarlibPreviewView:Create(param)
  return ClassList.VarlibPreviewView.new(param)
end

function VarlibPreviewView:Init(param)
  self.super:Init(param)
end

function VarlibPreviewView:GetHandleNodes()
end

function VarlibPreviewView:InitView()
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(6)
  end
  self.widgets = {}
  self.widgets.menu = self.root:getChild("menu")
  self.widgets.menulist = self.widgets.menu:getChild("menulist")
  self.widgets.preview = self.root:getChild("preview")
  self.widgets.previewicon = self.widgets.preview:getChild("typeicon")
  self.widgets.previewtitle = self.widgets.preview:getChild("title")
  self.widgets.previewclose = self.widgets.preview:getChild("close")
  self.widgets.previewlist = self.widgets.preview:getChild("itemlist")
end
