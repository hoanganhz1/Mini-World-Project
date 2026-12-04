local WorkSpaceCreateCtrl = Class("WorkSpaceCreateCtrl", ClassList.UIBaseCtrl)

function WorkSpaceCreateCtrl:Create(param)
  return ClassList.WorkSpaceCreateCtrl.new(param)
end

function WorkSpaceCreateCtrl:Init(param)
end

function WorkSpaceCreateCtrl:Start()
  RegNotFilterEditBox("WorkSpaceCreateBodyContactEdit")
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WorkSpaceCreateCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:Refresh()
end

function WorkSpaceCreateCtrl:Reset()
end

function WorkSpaceCreateCtrl:TickBtnOnClick()
  self.view:UpdateTickBtn()
end

function WorkSpaceCreateCtrl:ShowAgreement()
end

function WorkSpaceCreateCtrl:ShowAgreement2()
  local tmpUrl = ClientUrl:GetUrlString("HttpWorkSpace", "/activity/docs/operate_rule_V1_A20210520.html")
  SdkManager:BrowserShowWebpage(tmpUrl)
end

function WorkSpaceCreateCtrl:CloseCallBack()
  GetInst("UIManager"):Show(self.define.uiName)
end

function WorkSpaceCreateCtrl:EnsureCallBack()
  local name = self.view:GetNameEditContent()
  local desc = self.view:GetDescEditContent()
  local contact = self.view:GetContactEditContent()
  local cfg = gTools_WorkSpaceHead:ReadWorkSpaceHeadCfg()
  if cfg then
    local md5_name = cfg.name
    local b_upload = cfg.bup
    gTools_WorkSpaceHead:UploadHead(md5_name, gTools_WorkSpaceHead.handler(self, self.OnHeadUploaded))
  else
    ShowGameTips("\230\156\170\233\128\137\230\139\169\229\164\180\229\131\143")
  end
end

function WorkSpaceCreateCtrl:OnHeadUploaded(ret)
  local name = self.view:GetNameEditContent()
  local desc = self.view:GetDescEditContent()
  local contact = self.view:GetContactEditContent()
  local head_json = JSON:encode(ret)
  local head_base64 = ns_http.func.base64_encode(head_json)
  GetInst("WorkSpaceDataManager"):ReqRegisterStudio(head_base64, name, desc, contact, handler(self, self.RegisterCallback))
end

function WorkSpaceCreateCtrl:RegisterCallback(ret)
  print(ret)
  if ret and ret.code == 0 then
    ShowGameTips(GetS(60093))
    GetInst("UIManager"):Close("WorkSpaceCreateEnsure")
    GetInst("UIManager"):Close(self.define.uiName)
    GetInst("UIManager"):GetCtrl("WorkSpaceLobby"):WorkSpaceCreatePreCheck()
  elseif ret and ret.code ~= 0 then
    ShowGameTips(ret.msg)
  else
    ShowGameTips(GetS(60094))
  end
end

function WorkSpaceCreateCtrl:OKBtnOnClick()
  local name = self.view:GetNameEditContent()
  local desc = self.view:GetDescEditContent()
  local contact = self.view:GetContactEditContent()
  if name == "" or desc == "" or contact == "" then
    ShowGameTips(GetS(60095))
    return
  end
  if not self.view:IsSelectedHeadIcon() then
    ShowGameTips(GetS(60096))
    return
  end
  if not self.view:IsSelectTickBtn() then
    ShowGameTips(GetS(60097))
    return
  end
  local param = {}
  param.close_callback = handler(self, self.CloseCallBack)
  param.ensure_callback = handler(self, self.EnsureCallBack)
  GetInst("UIManager"):Hide(self.define.uiName)
  GetInst("UIManager"):Open("WorkSpaceCreateEnsure", param)
end

function WorkSpaceCreateCtrl:HeadIconSelectCallBack(path)
  self.view:SetSelectedHeadIcon(path)
end

function WorkSpaceCreateCtrl:HeadBtn_OnClick()
  gTools_WorkSpaceHead:AddCoverPicture(gTools_WorkSpaceHead.handler(self, self.HeadIconSelectCallBack))
end

function WorkSpaceCreateCtrl:NameEdit_OnFocusGained()
  self.view:NameEditOnFocusGained()
end

function WorkSpaceCreateCtrl:NameEdit_OnFocusLost()
  local text = ReplaceFilterString(self.view:GetNameEditContent())
  self.view:NameEditOnFocusLost(text)
end

function WorkSpaceCreateCtrl:NameEdit_OnClick()
end

function WorkSpaceCreateCtrl:DescEdit_OnFocusGained()
  self.view:DescEditOnFocusGained()
end

function WorkSpaceCreateCtrl:DescEdit_OnFocusLost()
  local text = ReplaceFilterString(self.view:GetDescEditContent())
  self.view:DescEditOnFocusLost(text)
end

function WorkSpaceCreateCtrl:ContactEdit_OnFocusGained()
  self.view:ContactEditOnFocusGained()
end

function WorkSpaceCreateCtrl:ContactEdit_OnFocusLost()
  local text = ReplaceFilterString(self.view:GetContactEditContent())
  self.view:ContactEditOnFocusLost(text)
end

function WorkSpaceCreateCtrl:ContactEdit_OnClick()
end

function WorkSpaceCreateCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
