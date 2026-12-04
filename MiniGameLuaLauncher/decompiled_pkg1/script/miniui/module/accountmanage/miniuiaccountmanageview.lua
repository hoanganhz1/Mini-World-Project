local MiniUIAccountManageView = Class("MiniUIAccountManageView", ClassList.UIBaseView)

function MiniUIAccountManageView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountManageView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChild("n9")
  widgets.txt_uin = self.root:getChild("n18")
  widgets.btn_bindMail = self.root:getChild("n19")
  widgets.btn_modifyPasswd = self.root:getChild("n20")
  widgets.btn_setPasswd = self.root:getChild("n21")
  widgets.btn_setUname = self.root:getChild("btn_setUname")
  widgets.btn_safe = self.root:getChild("btn_safe")
  widgets.btn_retrieve = self.root:getChild("btn_retrieve")
  widgets.btn_switch = self.root:getChild("btn_switch")
  widgets.txt_tips = self.root:getChild("n14")
  widgets.txt_title = self.root:getChild("n11")
  widgets.txt_uinTips = self.root:getChild("n17")
  self.c1Controller = self.root:getController("c1")
  widgets.btn_tips_agree = self.root:getChild("n32")
  widgets.btn_tips_back = self.root:getChildByPath("n30.n6")
  widgets.btn_tips_close = self.root:getChildByPath("n30.n5")
  widgets.btn_uname_back = self.root:getChildByPath("n36.n6")
  widgets.btn_uname_close = self.root:getChildByPath("n36.n5")
  widgets.input_name_uname = self.root:getChild("n43")
  widgets.btn_uname_submit = self.root:getChild("n40")
  widgets.txt_uname_passwd = self.root:getChild("n44")
  widgets.input_uname_passwd = self.root:getChild("n46")
  widgets.txt_uname_passwd2 = self.root:getChild("n47")
  widgets.input_uname_passwd2 = self.root:getChild("n49")
  widgets.img_uname_passwd2 = self.root:getChild("n48")
  widgets.img_uname_nameBkg = self.root:getChild("n64")
  widgets.img_uname_paswdBkg = self.root:getChild("n66")
  widgets.img_uname_confirmPaswdBkg = self.root:getChild("n68")
  widgets.txt_uname_nameTips = self.root:getChild("n65")
  widgets.txt_uname_paswdTips = self.root:getChild("n67")
  widgets.txt_uname_confirmPaswdTips = self.root:getChild("n69")
  widgets.txt_result_uid = self.root:getChild("n56")
  widgets.txt_result_uname = self.root:getChild("n57")
  widgets.txt_result_passwd = self.root:getChild("n58")
  widgets.txt_result_bindTips = self.root:getChild("n59")
  widgets.btn_result_bind = self.root:getChild("n61")
  widgets.btn_result_save = self.root:getChild("n60")
  widgets.btn_result_back = self.root:getChildByPath("n50.n6")
  widgets.btn_result_close = self.root:getChildByPath("n50.n5")
  widgets.txt_uname = self.root:getChild("n74")
  widgets.txt_unameTitle = self.root:getChild("n73")
  self.root:SetFrameLevel(3000)
end

function MiniUIAccountManageView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIAccountManageView:OnShow()
  if GetClientInfo():isPC() then
    self.widgets.btn_result_save:setTitle(GetS(120130))
  else
    self.widgets.btn_result_save:setTitle(GetS(1000102))
  end
end

function MiniUIAccountManageView:ShowController(showType)
  if showType == self.define.ShowType.EmailBindingAward then
    self:SetControllerIndex(1)
  else
    self:SetControllerIndex(0)
  end
end

function MiniUIAccountManageView:SetControllerIndex(index)
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUIAccountManageView:SetTitle(text)
  self.widgets.txt_title:setText(text)
end

function MiniUIAccountManageView:SetAccountID(text)
  self.widgets.txt_uin:setText(text)
end

function MiniUIAccountManageView:SetTipsText(text)
  self.widgets.txt_tips:setText(text)
end

function MiniUIAccountManageView:ShowAccountManageUIPlane(showType, isHasPassword)
  local t = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
  if GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
    self.widgets.btn_switch:setVisible(true)
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "view")
  else
    self.widgets.btn_switch:setVisible(false)
  end
  if IsEnableNewLogin and IsEnableNewLogin() then
    if GetInst("AccountSysConfig"):GetNewFindAccountStatus() then
      self.widgets.btn_retrieve:setVisible(true)
      standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "view")
    else
      self.widgets.btn_retrieve:setVisible(false)
    end
  elseif GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
    self.widgets.btn_retrieve:setVisible(false)
  else
    self.widgets.btn_retrieve:setVisible(true)
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "view")
  end
  local showAccountManage = showType == self.define.ShowType.MinilobbyAccountManage
  if showAccountManage then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountsafe", "view")
    self.widgets.btn_safe:setVisible(true)
    local isBindMail = AccountManager:hasBindedEmail() == 1
    if isHasPassword then
      if isBindMail then
        self.widgets.btn_setPasswd:setVisible(false)
        self.widgets.btn_modifyPasswd:setVisible(true)
        self.widgets.btn_bindMail:setVisible(false)
      else
        self.widgets.btn_setPasswd:setVisible(false)
        self.widgets.btn_modifyPasswd:setVisible(false)
        self.widgets.btn_bindMail:setVisible(true)
      end
    else
      self.widgets.btn_setPasswd:setVisible(true)
      self.widgets.btn_modifyPasswd:setVisible(false)
      self.widgets.btn_bindMail:setVisible(false)
    end
    local isHasUserName = AccountManager:hasUserName() == 1
    if not isHasUserName then
      self.widgets.btn_setUname:setVisible(true)
    else
      self.widgets.btn_setUname:setVisible(false)
    end
  else
    self.widgets.btn_safe:setVisible(false)
    self.widgets.btn_setPasswd:setVisible(false)
    self.widgets.btn_modifyPasswd:setVisible(false)
    self.widgets.btn_bindMail:setVisible(false)
    self.widgets.btn_setUname:setVisible(false)
  end
  if LoginManager:IsSupportMergeSDK() then
    self.widgets.btn_safe:setVisible(false)
    self.widgets.btn_setPasswd:setVisible(false)
    self.widgets.btn_modifyPasswd:setVisible(false)
    self.widgets.btn_bindMail:setVisible(false)
    self.widgets.btn_setUname:setVisible(false)
  end
  if showType == self.define.ShowType.EmailBindingAward then
    self.widgets.btn_tips_back:setVisible(false)
    self.widgets.btn_uname_back:setVisible(false)
  end
end

function MiniUIAccountManageView:stringBlankToLine(str)
  local txtArray = utils.split(str, " ")
  local tmpTxt = ""
  if 1 < #txtArray then
    for key, var in ipairs(txtArray) do
      if var ~= "" then
        if 1 < key then
          tmpTxt = tmpTxt .. "\n"
        end
        tmpTxt = tmpTxt .. var
      end
    end
  else
    tmpTxt = str
  end
  return tmpTxt
end
