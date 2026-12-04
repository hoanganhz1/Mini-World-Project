local WorkSpaceSearchCtrl = Class("WorkSpaceSearchCtrl", ClassList.UIBaseCtrl)

function WorkSpaceSearchCtrl:Create(param)
  return ClassList.WorkSpaceSearchCtrl.new(param)
end

function WorkSpaceSearchCtrl:Init(param)
end

function WorkSpaceSearchCtrl:Start()
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WorkSpaceSearchCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:Refresh()
end

function WorkSpaceSearchCtrl:Reset()
end

function WorkSpaceSearchCtrl:OnFocusLost()
  local param = self.model:GetIncomingParam()
end

function WorkSpaceSearchCtrl:OnEnterPressed()
end

function WorkSpaceSearchCtrl:SearchInputBtn_OnClick()
  local input = self.view:GetSearchEditContent()
  if input then
    GetInst("WorkSpaceInterface"):OpenSearchLobby({input = input})
    self:CloseBtnClicked()
  else
    ShowGameTips(GetS(60100))
  end
end

function WorkSpaceSearchCtrl:QueryDetailCallback(ret, data)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
    print(data.workSpaceId)
    local param = self.model:GetIncomingParam() or {}
    GetInst("WorkSpaceInterface"):OpenMainPage(param.viewType or 1, data.workSpaceId)
    GetInst("UIManager"):Close(self.define.uiName)
  else
    ShowGameTips(GetS(60101))
  end
end

function WorkSpaceSearchCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
