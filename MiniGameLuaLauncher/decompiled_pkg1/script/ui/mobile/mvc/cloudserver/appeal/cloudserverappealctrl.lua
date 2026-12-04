local CloudServerAppealCtrl = Class("CloudServerAppealCtrl", ClassList.UIBaseCtrl)

function CloudServerAppealCtrl:Create(param)
  return ClassList.CloudServerAppealCtrl.new(param)
end

function CloudServerAppealCtrl:Init(param)
end

function CloudServerAppealCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function CloudServerAppealCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.hadViewSafeTips = false
  self.view:RefreshContextEditRef()
end

function CloudServerAppealCtrl:Reset()
end

function CloudServerAppealCtrl:Context_OnFocusGained()
  self.view:Context_OnFocusGained()
end

function CloudServerAppealCtrl:Context_OnTabPressed()
  self.view:Context_OnFocusGained()
end

function CloudServerAppealCtrl:CancelBtn_OnClicked()
end

function CloudServerAppealCtrl:CloseBtn_OnClicked()
  GetInst("UIManager"):Close("CloudServerAppeal")
end

function CloudServerAppealCtrl:SubmitBtn_OnClicked()
  local inputText = self.view:GetContentText()
  if not self.hadViewSafeTips and (not inputText or inputText == "") then
    ShowGameTips(GetS(9793))
    return
  end
  if not self.hadViewSafeTips then
    ShowGameTips(GetS(9784))
    return
  end
  if not inputText or #inputText < 18 then
    ShowGameTips(GetS(9792))
    return
  end
  local incomingParam = self.model:GetIncomingParam() or {}
  local leftTime = incomingParam.leftTime or 0
  if math.ceil(leftTime / 86400) < 5 then
    ShowGameTips(GetS(9785))
    return
  end
  local _type = "server"
  local roomId = incomingParam.roomId or 0
  local msg = ns_http.func.base64_encode(inputText)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=appeal&type=" .. _type .. "&room_id=" .. roomId .. "&msg=" .. msg .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, function(ret)
      if ret and ret.ret == 0 then
        local incomingParam = self.model:GetIncomingParam() or {}
        if incomingParam.callbackFunc then
          incomingParam.callbackFunc()
        end
        GetInst("UIManager"):Close("CloudServerAppeal")
        MessageBox(4, GetS(9795) .. "#r#n" .. GetS(9786))
      else
        ShowGameTips(GetS(9799))
      end
    end, nil, nil, true)
  end
end

function CloudServerAppealCtrl:OpenSafeTipsView()
  OpenSafeTipsView()
  self.hadViewSafeTips = true
end
