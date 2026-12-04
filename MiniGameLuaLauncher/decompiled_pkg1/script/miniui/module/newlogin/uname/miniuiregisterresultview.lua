local MiniUIRegisterResultView = Class("MiniUIRegisterResultView", ClassList.UIBaseView)

function MiniUIRegisterResultView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIRegisterResultView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.text_title = self.root:getChild("title1")
  widgets.text_username = self.root:getChild("n80")
  widgets.text_uid = self.root:getChild("n84")
  widgets.text_passwd = self.root:getChild("n83")
  widgets.text_tips = self.root:getChild("n85")
  widgets.btn_bind = self.root:getChild("n89")
  widgets.btn_save = self.root:getChild("n79")
end

function MiniUIRegisterResultView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIRegisterResultView:ShowUnameTitle()
  self.widgets.text_tips:setText(GetS(55478))
end

function MiniUIRegisterResultView:ShowRegisterTitle()
  self.widgets.text_tips:setText(GetS(55478))
end

function MiniUIRegisterResultView:OnShow()
  if GetClientInfo():isPC() then
    self.widgets.btn_save:setTitle(GetS(120130))
  else
    self.widgets.btn_save:setTitle(GetS(1000102))
  end
end

function MiniUIRegisterResultView:ShowSelectPage(idx)
  if self.c1Controller then
    self.c1Controller:setSelectedIndex(idx or 0)
  end
end

function MiniUIRegisterResultView:GetInputPassword()
  return self.widgets.input_pwd:getText()
end

function MiniUIRegisterResultView:updateUserInfo(textInfo)
  local uidTxt = string.format("%s\239\188\154[color=#76B04A]%s[/color]", "UID", getShortUin(textInfo.uin) or "")
  self.widgets.text_uid:setText(uidTxt)
  local userNameTxt = string.format("%s[color=#76B04A]%s[/color]", GetS(55479), textInfo.uname)
  self.widgets.text_username:setText(userNameTxt)
  local passwordTxt = string.format("%s[color=#76B04A]%s[/color]", GetS(55480), textInfo.passwd)
  self.widgets.text_passwd:setText(passwordTxt)
end
