local VipContent2View = Class("VipContent2View", ClassList.UIBaseView)

function VipContent2View:Create(param)
  return ClassList.VipContent2View.new(param)
end

function VipContent2View:Init(param)
  self.super:Init(param)
end

function VipContent2View:SetBg()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/board_big_member.png")
end

function VipContent2View:SetCloseBtnVisible(bVisible)
  self.widgets.closeBtn:setVisible(bVisible)
end

function VipContent2View:RefreshPrivilege(count)
  self.widgets.text_privilege:setText(count)
  self.widgets.text_privilege2:setText(count)
end

function VipContent2View:RefreshMember(isMember)
  local controller = self.root:getController("c1")
  if isMember then
    controller:setSelectedIndex(1)
    self.widgets.btn_buy:setTitle(GetS(30258))
    local time, date = GetInst("MembersSysMgr"):GetMembersRepiredtime()
    self.widgets.text_time:setText(date)
    local now = getServerTime()
    local onedaySeconds = 86400
    local day = math.ceil((time - now) / onedaySeconds)
    if day <= 7 then
      self.widgets.text_remain:setText("<font color=\"#FFE1DF\">\229\137\169\228\189\153:</font><font size=\"38\">" .. day .. "</font><font size=\"26\" >\229\164\169</font>")
    else
      self.widgets.text_remain:setVisible(false)
      self.widgets.bg_remain:setVisible(false)
    end
  else
    controller:setSelectedIndex(0)
    self.widgets.btn_buy:setTitle(GetS(70787))
  end
end

function VipContent2View:CreateAwardView(date)
  if self.widgets.awardWidget then
    self.widgets.awardWidget.timeTitle:setText(GetS(70785) .. date)
    self.widgets.awardWidget.view:setVisible(true)
    return
  end
  self.widgets.awardWidget = {}
  self.widgets.awardWidget.view = UIPackage:createObject("OrderSwitch", "VipAward")
  self.widgets.awardWidget.closeBtn = self.widgets.awardWidget.view:getChild("close")
  self.widgets.awardWidget.timeTitle = self.widgets.awardWidget.view:getChild("time")
  self.widgets.awardWidget.timeTitle:setText(GetS(70785) .. date)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.awardWidget.closeBtn, UIEventType_Click, function(obj, context)
    self.widgets.awardWidget.view:setVisible(false)
  end)
  local scene = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  GetInst("MiniUIManager"):AdaptSpecialShapedScreen(self.widgets.awardWidget.view, {Type = "Normal"})
  self.widgets.awardWidget.view:SetFrameLevel(1014)
  scene:addChild(self.widgets.awardWidget.view)
end

function VipContent2View:Reset()
  if self.widgets.awardWidget and not tolua.isnull(self.widgets.awardWidget.view) then
    self.widgets.awardWidget.view:removeFromParent()
  end
end
