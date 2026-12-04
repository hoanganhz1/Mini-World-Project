local MiniUIMobileQuickView = Class("MiniUIMobileQuickView")

function MiniUIMobileQuickView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.text_phone = self.rootNode:getChild("context1")
  self.text_channel_desc = self.rootNode:getChild("context2")
  self.btn_login = self.rootNode:getChild("btn_bind")
  self.btn_otherLogin = self.rootNode:getChild("btn_else")
  self.btn_policy_check = self.rootNode:getChild("btn_policy_check")
  self.policy_content = self.rootNode:getChild("policy_content")
  self.policy_frame = self.policy_content:getGroup()
end

function MiniUIMobileQuickView:init(param)
  if self.closeBtn then
    if param and param.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
  self:initDesc(param)
end

function MiniUIMobileQuickView:initDesc(param)
  if self.text_phone and param and param.securityPhone then
    local phoneStr = tostring(param.securityPhone)
    self.text_phone:setText(phoneStr)
  end
  self.policy_frame:setVisible(true)
  if param and type(param.uiElement) == "table" then
    if self.text_channel_desc and param.uiElement.slogan then
      self.text_channel_desc:setText(param.uiElement.slogan)
    end
    if GShowNewPolicyFrame and GShowNewPolicyFrame() then
      self.btn_policy_check:setSelected(false)
      local txt = ns_version.new_policy.new_ui_tab.policyText
      if param.uiElement.privacyName and ns_version.new_policy.new_ui_tab.policyText2 then
        txt = string.format(ns_version.new_policy.new_ui_tab.policyText2, param.uiElement.privacyName)
      end
      self.policy_content:setText(txt)
    elseif param.uiElement.privacyName then
      self.policy_content:setText(string.format(GetS(120171), param.uiElement.privacyName))
    end
  end
end

function MiniUIMobileQuickView:isPolicySelect()
  return self.btn_policy_check:isSelected()
end

function MiniUIMobileQuickView:PlayBlink()
  if self.btn_policy_check then
    GTween:to(0, 1, 0.1):setTarget(self.btn_policy_check, Alpha_TweenPropType):setRepeat(3)
  end
end

function MiniUIMobileQuickView:getMobileOperatorDesc(type)
  type = type or 1
  local desc = ""
  if type == 1 then
    desc = GetS(120175)
  elseif type == 2 then
    desc = GetS(120176)
  elseif type == 3 then
    desc = GetS(120177)
  end
  return desc
end
