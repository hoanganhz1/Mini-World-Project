local MiniUIAccountBindView = Class("MiniUIAccountBindView", ClassList.UIBaseView)
local btnSwitchImage = {
  [1] = "ui://tpjbq5nmpqaqt",
  [2] = "ui://tpjbq5nmpqaq10"
}

function MiniUIAccountBindView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountBindView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.title = self.root:getChild("title1")
  widgets.btn_email_link = self.root:getChild("n173")
  widgets.btn_email_unlink = self.root:getChild("n128")
  widgets.input_email = self.root:getChild("n130")
  widgets.img_tag_email = self.root:getChild("n132")
  widgets.btn_fb_link = self.root:getChild("n152")
  widgets.btn_fb_unlink = self.root:getChild("n174")
  widgets.input_fb = self.root:getChild("n137")
  widgets.img_tag_fb = self.root:getChild("n179")
  widgets.btn_google_link = self.root:getChild("n156")
  widgets.btn_google_unlink = self.root:getChild("n175")
  widgets.input_google = self.root:getChild("n155")
  widgets.img_tag_google = self.root:getChild("n180")
  widgets.btn_apple_link = self.root:getChild("n161")
  widgets.btn_apple_unlink = self.root:getChild("n176")
  widgets.input_apple = self.root:getChild("n160")
  widgets.img_tag_apple = self.root:getChild("n181")
  widgets.btn_device_link = self.root:getChild("n169")
  widgets.btn_device_unlink = self.root:getChild("n177")
  widgets.text_device = self.root:getChild("n167")
  widgets.img_tag_device = self.root:getChild("n182")
  widgets.btn_bind_tips = self.root:getChild("n163")
  widgets.btn_verify_switch = self.root:getChild("n165")
  widgets.img_btn_verify_switch = self.root:getChildByPath("n165.n6")
  widgets.frame_tips = self.root:getChild("n178")
  widgets.group_email = widgets.btn_email_link:getGroup()
  widgets.group_facebook = widgets.btn_fb_link:getGroup()
  widgets.group_google = widgets.btn_google_link:getGroup()
  widgets.group_apple = widgets.btn_apple_link:getGroup()
  widgets.group_device = widgets.btn_device_link:getGroup()
  widgets.group_vertify = widgets.btn_verify_switch:getGroup()
end

function MiniUIAccountBindView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3101)
end

function MiniUIAccountBindView:OnShow()
end

function MiniUIAccountBindView:UpdateUI(bindstate)
  local UIName = self.define.UIName
  if IsOverseasVer() or isAbroadEvn() then
    local email = UIName[2]
    self:ShowOrHideUI(email, true)
    self:BindOrUnBindUI(email, bindstate[email])
    local facebook = UIName[5]
    local apple = UIName[7]
    local google = UIName[8]
    if not GetClientInfo():isPC() then
      if GetInst("AccountSysConfig"):GetCfgByKey("faceBookBtnCfg") then
        self:ShowOrHideUI(facebook, true)
      end
      if GetClientInfo():isApple() and GetInst("AccountSysConfig"):GetCfgByKey("appleBtnCfg") then
        self:ShowOrHideUI(apple, true)
      end
      if GetInst("AccountSysConfig"):GetCfgByKey("googleBtnCfg") then
        self:ShowOrHideUI(google, true)
      end
    end
    if bindstate[facebook] ~= nil then
      self:BindOrUnBindUI(facebook, bindstate[facebook])
      self.widgets.btn_fb_unlink:setVisible(false)
    end
    if bindstate[apple] ~= nil then
      self:BindOrUnBindUI(apple, bindstate[apple])
    end
    if bindstate[google] ~= nil then
      self:BindOrUnBindUI(google, bindstate[google])
    end
  else
    local apiid = GetClientInfo():GetAppId()
    for i = 1, #UIName do
      if bindstate[UIName[i]] ~= nil then
        if apiid == 5 and UIName[i] == "Email" then
          self:ShowOrHideUI(UIName[i], false)
        else
          self:ShowOrHideUI(UIName[i], true)
          self:BindOrUnBindUI(UIName[i], bindstate[UIName[i]])
        end
      end
    end
  end
  if if_show_acc_logincheck_switch() then
    self.widgets.group_vertify:setVisible(true)
    local state = AccountSafetyCheck:GetSwitchState()
    self:ShowBtnStatus(state)
  else
    self.widgets.group_vertify:setVisible(false)
  end
  if not _G.gIsShowBindTips then
    _G.gIsShowBindTips = true
    self.widgets.frame_tips:setVisible(true)
  end
end

function MiniUIAccountBindView:ShowOrHideUI(name, isShow)
  if name == "Email" then
    self.widgets.group_email:setVisible(isShow)
  elseif name == "FaceBook" then
    self.widgets.group_facebook:setVisible(isShow)
  elseif name == "Device" then
    self.widgets.group_device:setVisible(isShow)
  elseif name == "Apple" then
    self.widgets.group_apple:setVisible(isShow)
  elseif name == "Google" then
    self.widgets.group_google:setVisible(isShow)
  end
end

function MiniUIAccountBindView:BindOrUnBindUI(name, isBind)
  local str = GetS(3434)
  if isBind then
    if name == self.define.UIName[1] then
      str = AccountManager:getBindedPhoneWithEncryption()
    elseif name == self.define.UIName[2] then
      str = AccountManager:getBindedEmailWithEncryption()
    elseif name == self.define.UIName[5] then
      local id, nick = AccountManager:getBindedFaceBookWithEncryption()
      str = nick
    elseif name == self.define.UIName[7] then
      str = GetS(3416)
    elseif name == self.define.UIName[8] then
      str = GetS(3416)
    end
  end
  if name == "Email" then
    self.widgets.btn_email_link:setVisible(not isBind)
    self.widgets.btn_email_unlink:setVisible(isBind)
    self.widgets.img_tag_email:setVisible(isBind)
    self.widgets.input_email:setText(str)
  elseif name == "FaceBook" then
    self.widgets.btn_fb_link:setVisible(not isBind)
    self.widgets.btn_fb_unlink:setVisible(isBind)
    self.widgets.img_tag_fb:setVisible(isBind)
    self.widgets.input_fb:setText(str)
  elseif name == "Device" then
    self.widgets.btn_device_link:setVisible(not isBind)
    self.widgets.btn_device_unlink:setVisible(isBind)
    self.widgets.img_tag_device:setVisible(isBind)
  elseif name == "Apple" then
    self.widgets.btn_apple_link:setVisible(not isBind)
    self.widgets.btn_apple_unlink:setVisible(isBind)
    self.widgets.img_tag_apple:setVisible(isBind)
    self.widgets.input_apple:setText(str)
  elseif name == "Google" then
    self.widgets.btn_google_link:setVisible(not isBind)
    self.widgets.btn_google_unlink:setVisible(isBind)
    self.widgets.img_tag_google:setVisible(isBind)
    self.widgets.input_google:setText(str)
  end
end

function MiniUIAccountBindView:ShowBtnStatus(bStatus)
  if bStatus then
    self.widgets.img_btn_verify_switch:setURL(btnSwitchImage[1])
  else
    self.widgets.img_btn_verify_switch:setURL(btnSwitchImage[2])
  end
end
