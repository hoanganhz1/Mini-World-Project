local MiniUINewAccountView = Class("MiniUINewAccountView")

function MiniUINewAccountView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.txt_current_uin = self.rootNode:getChildByPath("n16")
  self.bt_switch_uin = self.rootNode:getChildByPath("n15")
  self.bt_password_manager = self.rootNode:getChildByPath("n17")
  self.bt_retrieve_account = self.rootNode:getChildByPath("n19")
  self.bt_bind_account = self.rootNode:getChildByPath("n21")
  self.bt_bind_safe = self.rootNode:getChildByPath("n23")
end

function MiniUINewAccountView:init(param)
  if self.txt_current_uin and param.curUin then
    self.txt_current_uin:setText(table.concat({
      GetS(32127),
      ": ",
      tostring(param.curUin)
    }))
  end
  self:RefreshAccountManageLayout(param.switchs or {})
end

function MiniUINewAccountView:RefreshAccountManageLayout(switchs)
  self.bt_switch_uin:setVisible(switchs.switch or false)
  self.bt_password_manager:setVisible(switchs.password or false)
  self.bt_retrieve_account:setVisible(switchs.find or false)
  self.bt_bind_account:setVisible(switchs.bind or false)
  self.bt_bind_safe:setVisible(switchs.safe or false)
  if self.bt_switch_uin:isVisible() then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "view")
  end
  if self.bt_password_manager:isVisible() then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "PasswordManagement", "view")
  end
  if self.bt_retrieve_account:isVisible() then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "view")
  end
  if self.bt_bind_account:isVisible() then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "AccountBinding", "view")
  end
  if self.bt_bind_safe:isVisible() then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "AccountSecurity", "view")
  end
end
