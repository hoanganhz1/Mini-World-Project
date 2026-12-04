local localTestToolCtrl = Class("localTestToolCtrl", ClassList.UIBaseCtrl)

function localTestToolCtrl:Create(param)
  return ClassList.localTestToolCtrl.new(param)
end

function localTestToolCtrl:Init(param)
  self.super:Init(param)
end

function localTestToolCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(7000)
end

function localTestToolCtrl:Refresh()
  self.super:Refresh()
end

function localTestToolCtrl:Reset()
  self.super:Reset()
end

function localTestToolCtrl:FGUIHandleEvent(eventName)
end

function localTestToolCtrl:M_closeClick()
  GetInst("MiniUIManager"):HideUI("localTestToolAutoGen")
end

function localTestToolCtrl:M_runClick()
  local str = self.view.widgets.m_input:getText()
  self.view.widgets.m_tips:setText("\230\143\144\231\164\186\229\140\186")
  threadpool:work(function()
    xpcall(function()
      local func = loadstring(str)
      if type(func) ~= "function" then
        self.view.widgets.m_tips:setText("\232\190\147\229\133\165\228\184\141\230\152\175\229\144\136\230\179\149\231\154\132lua\232\175\173\229\143\165")
        return
      end
      func()
    end, function()
      print(gDebugTraceback())
      self.view.widgets.m_tips:setText(debug.traceback())
    end)
  end)
end

function localTestToolCtrl:M_clearClick()
  self.view.widgets.m_input:setText("")
end

function localTestToolCtrl:M_pasteClick()
  local clipInfo = GetClientInfo():getClipBoard()
  if clipInfo and clipInfo ~= "" then
    self.view.widgets.m_input:setText(clipInfo)
  end
end

function localTestToolCtrl:M_socialClick()
  threadpool:work(function()
    xpcall(function()
      local rptInfo = {
        sceneid = 18,
        cardid = "MINI_MUTIPLAYERLOBBY_CONTAINER_1",
        compid = "SocialHallButton"
      }
      GetInst("SocialHallDataMgr"):ReqjoinSocialScene(nil, rptInfo)
    end, function()
      print(gDebugTraceback())
      self.view.widgets.m_tips:setText(debug.traceback())
    end)
  end)
end

function localTestToolCtrl:M_teamClick()
  threadpool:work(function()
    xpcall(function()
      GetInst("TeamupPreSetService"):openTeamupPreSet()
    end, function()
      print(gDebugTraceback())
      self.view.widgets.m_tips:setText(debug.traceback())
    end)
  end)
end
