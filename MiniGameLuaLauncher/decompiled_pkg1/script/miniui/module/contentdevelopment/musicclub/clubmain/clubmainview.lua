local clubMainView = Class("clubMainView", ClassList.UIBaseView)

function clubMainView:Create(param)
  return ClassList.clubMainView.new(param)
end

function clubMainView:Init(param)
  self.super:Init(param)
end

function clubMainView:InitViewSet()
  self.root:SetFrameLevel(1)
  self:GetTransition()
  self:GetCtrlAndTip()
end

function clubMainView:GetTransition()
  local content = self.root:getChild("n21")
  self.t0 = content:getTransition("t0")
  self.t0 = tolua.cast(self.t0, "miniui.Transition")
  self.t1 = content:getTransition("t1")
  self.t1 = tolua.cast(self.t1, "miniui.Transition")
  self.t2 = content:getTransition("t2")
  self.t2 = tolua.cast(self.t2, "miniui.Transition")
  self.t3 = content:getTransition("t3")
  self.t3 = tolua.cast(self.t3, "miniui.Transition")
  self.comboxTration = content:getTransition("Combo")
  self.comboxTration = tolua.cast(self.comboxTration, "miniui.Transition")
  self.crazyTration = content:getTransition("Crazy")
  self.crazyTration = tolua.cast(self.crazyTration, "miniui.Transition")
end

function clubMainView:GetCtrlAndTip()
  self.widgets.n0typeCtrl = self.widgets.n21N0N0:getController("m2_style")
  self.widgets.n1typeCtrl = self.widgets.n21N1N0:getController("m2_style")
  self.widgets.n2typeCtrl = self.widgets.n21N2N0:getController("m2_style")
  self.widgets.n3typeCtrl = self.widgets.n21N3N0:getController("m2_style")
  self.widgets.n00typeCtrl = self.widgets.n21N0:getController("style")
  self.widgets.n01typeCtrl = self.widgets.n21N1:getController("style")
  self.widgets.n02typeCtrl = self.widgets.n21N2:getController("style")
  self.widgets.n03typeCtrl = self.widgets.n21N3:getController("style")
  self.b1tiptext = self.widgets.n21N0N0:getChildByPath("n9.m1_tipText")
  self.b2tiptext = self.widgets.n21N1N0:getChildByPath("n9.m1_tipText")
  self.b3tiptext = self.widgets.n21N2N0:getChildByPath("n9.m1_tipText")
  self.b4tiptext = self.widgets.n21N3N0:getChildByPath("n9.m1_tipText")
  self.b1tip = self.widgets.n21N0N0:getChild("n9")
  self.b2tip = self.widgets.n21N1N0:getChild("n9")
  self.b3tip = self.widgets.n21N2N0:getChild("n9")
  self.b4tip = self.widgets.n21N3N0:getChild("n9")
end

function clubMainView:SetShow(show)
  self.widgets.timerCount:setVisible(show)
end

function clubMainView:SetTimeCount(count)
  local urls = {
    "ui/mobile/texture0/bigtex/wfms_shuzi01.png",
    "ui/mobile/texture0/bigtex/wfms_shuzi02.png",
    "ui/mobile/texture0/bigtex/wfms_shuzi03.png"
  }
  local url = urls[count]
  if url then
    if not self.widgets.timerCount:isVisible() then
      self:SetShow(true)
    end
    self.widgets.timerCount:setIcon(url)
  else
    self:SetShow(false)
  end
end

function clubMainView:SwictichButtonCrazy(isCrazy)
  local Ctrls = {
    self.widgets.n0typeCtrl,
    self.widgets.n1typeCtrl,
    self.widgets.n2typeCtrl,
    self.widgets.n3typeCtrl
  }
  local Ctrls1 = {
    self.widgets.n00typeCtrl,
    self.widgets.n01typeCtrl,
    self.widgets.n02typeCtrl,
    self.widgets.n03typeCtrl
  }
  local index = 0
  if isCrazy then
    index = 1
  else
    index = 0
  end
  for i = 1, #Ctrls do
    Ctrls[i]:setSelectedIndex(index)
    Ctrls1[i]:setSelectedIndex(index)
  end
end

function clubMainView:KeyTouch(obj, isDown)
  local btnControll = obj:getController("button")
  if isDown then
    btnControll:setSelectedIndex(1)
  else
    btnControll:setSelectedIndex(0)
  end
end
