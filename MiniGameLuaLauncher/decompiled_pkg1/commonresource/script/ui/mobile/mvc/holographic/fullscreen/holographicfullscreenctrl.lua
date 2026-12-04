local HolographicFullScreenCtrl = Class("HolographicFullScreenCtrl", ClassList.UIBaseCtrl)

function HolographicFullScreenCtrl:Create(param)
  return ClassList.HolographicFullScreenCtrl.new(param)
end

function HolographicFullScreenCtrl:Init(param)
end

function HolographicFullScreenCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function HolographicFullScreenCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  local param = self.model:GetIncomingParam()
  if type(param) ~= "table" or type(param.images) ~= "table" or #param.images == 0 then
    self:CloseBtnClicked()
    return
  end
  self.define.images = param.images
  self.define.curent_select_index = param.selected
  self.view:RefreshView()
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function HolographicFullScreenCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function HolographicFullScreenCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HolographicFullScreenCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function HolographicFullScreenCtrl:LeftBtnClicked()
  local ntotal = #self.define.images
  self.define.curent_select_index = (self.define.curent_select_index - 1) % ntotal
  if self.define.curent_select_index == 0 then
    self.define.curent_select_index = ntotal
  end
  self.view:RefreshView()
end

function HolographicFullScreenCtrl:RightBtnClicked()
  local ntotal = #self.define.images
  self.define.curent_select_index = self.define.curent_select_index % ntotal + 1
  self.view:RefreshView()
end
