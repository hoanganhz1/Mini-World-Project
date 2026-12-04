local MiniUICreateUnameView = Class("MiniUICreateUnameView", ClassList.UIBaseView)

function MiniUICreateUnameView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUICreateUnameView:ShowNode(isShow)
  self.root:setVisible(isShow)
end

function MiniUICreateUnameView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.input_uname = self.root:getChildByPath("n52.n76")
  widgets.input_paswd = self.root:getChildByPath("n86.n77")
  widgets.input_paswd_repeat = self.root:getChildByPath("n87.n83")
  widgets.btn_watch_passwd_repeat = self.root:getChildByPath("n87.n82")
  widgets.btn_watch_passwd = self.root:getChildByPath("n86.n64")
  widgets.btn_confirm = self.root:getChild("n50")
  widgets.text_tips_uname = self.root:getChild("n88")
  widgets.text_tips_uname:setText(" ")
  widgets.text_tips_passwd = self.root:getChild("n89")
  widgets.text_tips_passwd:setText(" ")
  widgets.text_tips_passwd_repeat = self.root:getChild("n90")
  widgets.text_tips_passwd_repeat:setText(" ")
  widgets.text_password_title = self.root:getChild("n79")
  widgets.group_passwd_repeat = widgets.text_tips_passwd_repeat:getGroup()
end

function MiniUICreateUnameView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUICreateUnameView:OnShow()
end

function MiniUICreateUnameView:GetInputUname()
  return self.widgets.input_uname:getText()
end

function MiniUICreateUnameView:GetInputPassword()
  return self.widgets.input_paswd:getText()
end

function MiniUICreateUnameView:GetInputPasswordRepeat()
  return self.widgets.input_paswd_repeat:getText()
end
