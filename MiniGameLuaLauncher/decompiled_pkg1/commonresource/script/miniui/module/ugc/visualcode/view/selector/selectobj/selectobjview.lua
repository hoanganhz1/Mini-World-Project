local SelectObjView = Class("SelectObjView", ClassList.UIBaseView)

function SelectObjView:Create(param)
  return ClassList.SelectObjView.new(param)
end

function SelectObjView:Init(param)
  self.super:Init(param)
end

function SelectObjView:GetHandleNodes()
end

function SelectObjView:InitView()
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FrameLevelDef.BACKGROUND.Strata)
    self.root:SetFrameLevel(FrameLevelDef.BACKGROUND.SceneEditorSelectObj)
  end
  self.widgets = {}
  self.widgets.back = self.root:getChild("back")
  self.widgets.finsh = self.root:getChild("finsh")
  self.widgets.show = self.root:getChild("show")
  local main = self.root:getChild("main")
  self.widgets.add = main:getChild("add")
  self.widgets.hide = main:getChild("hide")
  self.mainlist = main:getChild("itemlist")
  self.title = main:getChild("title")
  self:SetFinishBtnVisible(false)
  self.objattrframe = main:getChild("attr")
  self.widgets.objattr = self.objattrframe:getChild("objattr")
  local icon = self.objattrframe:getChild("icon")
  if icon then
    icon:setURL("ui://ugc_visualcode/icon_obj_41")
  end
  self:SetObjEditorVisible(false)
end

function SelectObjView:SetTitle(str)
  self.title:setText(str)
  local title = self.widgets.show:getChild("title")
  title:setText(str)
end

function SelectObjView:SetVewicon(id)
  local normalIcon = self.widgets.show:getChild("icon")
  if id == 1 then
    normalIcon:setURL("ui://ugc_visualcode/icon_var_21")
  elseif id == 2 then
    normalIcon:setURL("ui://ugc_visualcode/icon_var_31")
  elseif id == 3 then
    normalIcon:setURL("ui://ugc_visualcode/icon_var_301")
  else
    normalIcon:setURL("ui://ugc_visualcode/icon_obj_41")
  end
end

function SelectObjView:SwitchView(index)
  local curController = self.root:getController("c1")
  if curController then
    curController:setSelectedIndex(index or 0)
  end
end

function SelectObjView:SetFinishBtnVisible(bshow)
  self.widgets.finsh:setVisible(bshow)
end

function SelectObjView:SetObjEditorVisible(visable)
  self.objattrframe:setVisible(visable)
end
