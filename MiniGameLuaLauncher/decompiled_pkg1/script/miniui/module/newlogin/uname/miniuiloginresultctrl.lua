local MiniUILoginResultCtrl = Class("MiniUILoginResultCtrl", ClassList.UIBaseCtrl)

function MiniUILoginResultCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginResultCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {
    createuname = "createuname",
    register = "register",
    modifyPaswd = "modifyPaswd"
  }
end

function MiniUILoginResultCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_bind, UIEventType_Click, self.OnBtnBindEmailClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_save, UIEventType_Click, self.OnBtnSaveAlbumClick, self)
end

function MiniUILoginResultCtrl:OnBtnSaveAlbumClick()
  local incommingData = self.model:GetIncomingParam()
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  if incommingData then
    self:SaveUserName2File(incommingData.uin, incommingData.uname or incommingData.Uname, incommingData.passwd)
    if GetClientInfo():isAndroid() or GetClientInfo():isApple() then
    else
      self:OnBtnCloseClick()
    end
  end
end

function MiniUILoginResultCtrl:OnBtnBindEmailClick()
  local function callback(type)
    print("OnBtnResultBindClick = result = ", type)
    
    local callfunc = self.model:GetCallbackFunc()
    if callfunc then
      callfunc()
    end
    self.model:SetCallbackFunc(nil)
  end
  
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "bind", callFunc = callback})
  GetInst("MiniUIManager"):CloseUI("MiniUILoginResultAutoGen")
end

function MiniUILoginResultCtrl:OnShow()
  local incommingData = self.model:GetIncomingParam()
  print("MiniUILoginResultCtrl:OnShow() incommingData = ", incommingData)
  self.view:updateUserInfo(incommingData)
  if incommingData.showType == self.define.ShowType.createuname then
    self.view:ShowUnameTitle()
  elseif incommingData.showType == self.define.ShowType.register then
    self.view:ShowRegisterTitle()
    self.model:SetCallbackFunc(incommingData.callfunc)
  elseif incommingData.showType == self.define.ShowType.modifyPaswd then
    self.view:ShowModifyPaswdView()
    self.model:SetCallbackFunc(incommingData.callfunc)
  end
  self.view:OnShow()
end

function MiniUILoginResultCtrl:Refresh()
end

function MiniUILoginResultCtrl:OnRemove()
end

function MiniUILoginResultCtrl:OnBtnCloseClick()
  local incommingData = self.model:GetIncomingParam()
  if incommingData.showType == self.define.ShowType.register then
    local callfunc = self.model:GetCallbackFunc()
    if callfunc then
      callfunc()
    end
    self.model:SetCallbackFunc(nil)
  end
  GetInst("MiniUIManager"):CloseUI("MiniUILoginResultAutoGen")
end

function MiniUILoginResultCtrl:SaveUserName2File(uin, uname, passwd)
  local incommingData = self.model:GetIncomingParam()
  local uin = uin or GetMyUin()
  local nickName = incommingData.NickName or ""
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
      local content = self:GetSaveFileContent(uin, nickName, incommingData)
      print("MiniUILoginResultCtrl:title = ", title)
      print("MiniUILoginResultCtrl:content = ", content)
      print("MiniUILoginResultCtrl:path = ", path)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        ShowLoginTips(GetS(9165))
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
      local content = self:GetSaveFileContent(uin, nickName, incommingData)
      GetClientInfo():clickCopy(content)
      ShowLoginTips(GetS(50626))
    else
      self:SaveSnapshot()
    end
  else
    self:SaveSnapshot()
  end
end

function MiniUILoginResultCtrl:SaveSnapshot()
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

function MiniUILoginResultCtrl:GetSaveFileContent(uin, nickName, saveData)
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  local str_uname = GetS(55479)
  local Password = saveData and saveData.passwd or ""
  local question1 = saveData and saveData.question1 or ""
  local question2 = saveData and saveData.question2 or ""
  local answer1 = saveData and saveData.answer1 or ""
  local answer2 = saveData and saveData.answer2 or ""
  local username = saveData and saveData.uname or saveData.Uname or ""
  local title = nickName .. GetS(9167)
  content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. Password .. "\n" .. str_uname .. " " .. username .. "\n"
  if question1 ~= "" and answer1 ~= "" and question2 ~= "" and answer2 ~= "" then
    content = content .. str_q1 .. ": " .. question1 .. "\n" .. str_a .. ": " .. answer1 .. "\n" .. str_q2 .. ": " .. question2 .. "\n" .. str_a .. ": " .. answer2
  end
  print("MiniUILoginResultCtrl GetSaveFileContent content = ", content)
  return content
end
