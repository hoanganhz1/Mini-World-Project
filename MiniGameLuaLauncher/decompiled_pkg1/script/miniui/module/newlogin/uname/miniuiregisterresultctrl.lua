local MiniUIRegisterResultCtrl = Class("MiniUIRegisterResultCtrl", ClassList.UIBaseCtrl)

function MiniUIRegisterResultCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIRegisterResultCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {
    createuname = "createuname",
    register = "register"
  }
end

function MiniUIRegisterResultCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_bind, UIEventType_Click, self.OnBtnBindEmailClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_save, UIEventType_Click, self.OnBtnSaveAlbumClick, self)
end

function MiniUIRegisterResultCtrl:OnBtnSaveAlbumClick()
  local incommingData = self.model:GetIncomingParam()
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  if incommingData then
    self:SaveUserName2File(incommingData.uin, incommingData.uname, incommingData.passwd)
  end
end

function MiniUIRegisterResultCtrl:OnBtnBindEmailClick()
  local function callback(type)
    print("OnBtnResultBindClick = result = ", type)
    
    local callfunc = self.model:GetCallbackFunc()
    if callfunc then
      callfunc()
    end
    self.model:SetCallbackFunc(nil)
  end
  
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {
    ShowType = "bind",
    callFunc = callback,
    fromType = "register"
  })
  GetInst("MiniUIManager"):CloseUI("MiniUIRegisterResultAutoGen")
end

function MiniUIRegisterResultCtrl:OnShow()
  local incommingData = self.model:GetIncomingParam()
  print("MiniUIRegisterResultCtrl:OnShow() incommingData = ", incommingData)
  self.view:updateUserInfo(incommingData)
  if incommingData.showType == self.define.ShowType.createuname then
    self.view:ShowUnameTitle()
  elseif incommingData.showType == self.define.ShowType.register then
    self.view:ShowRegisterTitle()
    self.model:SetCallbackFunc(incommingData.callfunc)
  end
  self.view:OnShow()
end

function MiniUIRegisterResultCtrl:Refresh()
end

function MiniUIRegisterResultCtrl:OnRemove()
end

function MiniUIRegisterResultCtrl:OnBtnCloseClick()
  local incommingData = self.model:GetIncomingParam()
  if incommingData.showType == self.define.ShowType.register then
    local callfunc = self.model:GetCallbackFunc()
    if callfunc then
      callfunc()
    end
    self.model:SetCallbackFunc(nil)
  end
  GetInst("MiniUIManager"):CloseUI("MiniUIRegisterResultAutoGen")
end

function MiniUIRegisterResultCtrl:SaveUserName2File(uin, uname, passwd)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  local password = passwd
  local username = uname
  if nickName ~= "" then
    nickName = nickName .. " "
  end
  local digital_pw = GetS(3073)
  local str_uname = GetS(55479)
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. " " .. username .. "\n"
      print("MiniUIActivateAccountMain:title = ", title)
      print("MiniUIActivateAccountMain:content = ", content)
      print("MiniUIActivateAccountMain:path = ", path)
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        ShowLoginTips(GetS(9165), function()
          self:OnBtnCloseClick()
        end)
      end
    end
    local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
    if save_profile_dir then
      local fileName = "micro_account"
      local content = uin .. "\n"
      local path = save_profile_dir .. "/" .. fileName .. ".txt"
      Log("path = " .. path .. ", content = " .. content)
      local mf = io.open(path, "a")
      if mf then
        Log("----OK----")
        mf:write(content)
        mf:close()
      end
    end
  elseif GetClientInfo():isApple() then
    if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
      local title = nickName .. GetS(9167)
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. ": " .. username .. "\n"
      GetClientInfo():clickCopy(content)
      ShowLoginTips(GetS(50626), function()
        self:OnBtnCloseClick()
      end)
    else
      self:SaveSnapshot()
    end
  else
    self:SaveSnapshot()
  end
end

function MiniUIRegisterResultCtrl:SaveSnapshot()
  SetSnapshottypeValue(100)
  SnapshotForShare:requestSaveSnapshot(1)
  threadpool:work(function()
    local i = 1
    while 1 < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        ShowLoginTips(GetS(9166), function()
          self:OnBtnCloseClick()
        end)
        return
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end
