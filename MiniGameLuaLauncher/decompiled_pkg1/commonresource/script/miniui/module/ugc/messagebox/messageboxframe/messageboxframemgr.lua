local MessageBoxFrameMgr = ClassEx("MessageBoxFrameMgr")
local instance
local t_type = {
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3017,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3047,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3054,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 3010
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3010,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui4.png",
    uv = {
      x = 952,
      y = 230,
      w = 69,
      h = 70
    },
    leftNameId = 428,
    rightNameId = 429,
    leftUvA = true
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 430,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 431,
    rightNameId = 3053
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 432,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 433
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 434,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 433,
    rightNameId = 723
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 787,
    rightNameId = 788
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    }
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3861,
    rightNameId = 3862
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3761,
    rightNameId = 3762
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4836,
    rightNameId = 4838
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4887,
    rightNameId = 4883
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 5241,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 1065,
    rightNameId = 1066
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 9140,
    rightNameId = 9141
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 7303
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 1287,
    rightNameId = 3862
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 3934
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 9171,
    rightNameId = 9172
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 9228
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3862,
    rightNameId = 9192
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 381,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4836,
    rightNameId = 3862
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 20509,
    rightNameId = 3862
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 3010
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 970,
    rightNameId = 21682
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 21778,
    rightNameId = 3862
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 20638,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 12606,
    rightNameId = 12611
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 9544,
    rightNameId = 9543
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 970,
    rightNameId = 9697
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 22026,
    rightNameId = 969
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 22027,
    rightNameId = 3536
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4836,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 100207,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3010,
    rightNameId = 34000
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 25831,
    rightNameId = 12606
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 25831,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 969
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 35523,
    rightNameId = 35524
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 35524
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 33154,
    rightNameId = 4102
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 33160,
    rightNameId = 3922
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 970,
    rightNameId = 33123
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 4102
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4102,
    rightNameId = 970
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 32121,
    rightNameId = 3010
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 100715,
    rightNameId = 100716
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 41223,
    rightNameId = 3934
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 177,
    rightNameId = 101033
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 26042,
    rightNameId = 26043
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 21852
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 26042,
    rightNameId = 26023
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 110106
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 9712,
    rightNameId = 3771
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 3536
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 21629,
    rightNameId = 21682
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 34271
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 1000802
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 1000711,
    rightNameId = 3481
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 4500,
    rightNameId = 4501
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 381
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3010,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 23087
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 181106
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 300370,
    rightNameId = 3018
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 3018,
    rightNameId = 1006201
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 1110010,
    rightNameId = 157
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    centerNameId = 157
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 192032,
    rightNameId = 192031
  },
  {
    iconPath = "ui/mobile/ui2.png",
    uv = {
      x = 885,
      y = 449,
      w = 61,
      h = 61
    },
    leftNameId = 192035,
    rightNameId = 192034
  }
}

function MessageBoxFrameMgr:Init()
  self.MessageBox_Callback = nil
  self.MessageBox_CallbackData = nil
  self.ClickAnyWhereHide = false
  self.t_MessageBoxBtnCD = {}
  self.MessageBox_closeCallback = nil
  self.CameraViewMsgBoxRightBtnNotClicked = nil
  self.clientString = ""
  self.clientUserData = {
    0,
    0,
    0,
    0,
    0,
    0
  }
  self.clientUserDataLL = 0
end

function MessageBoxFrameMgr:GetInst()
  if instance == nil then
    instance = ClassList.MessageBoxFrameMgr.instance()
  end
  return instance
end

function MessageBoxFrameMgr:GetCtrl()
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return {
      MessageBoxFrameRightBtn_OnClick = function(self)
        MessageBoxFrameRightBtn_OnClick()
      end
    }
  end
  local autogen = GetInst("MiniUIManager"):GetUI("MessageBoxFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function MessageBoxFrameMgr:OpenUI(param)
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    getglobal("MessageBoxFrame"):Show()
    return
  end
  param = param or {}
  local autogen = GetInst("MiniUIManager"):GetUI("MessageBoxFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture",
      "miniui/miniworld/commonButton",
      "miniui/miniworld/common"
    })
    SceneEditorUIInterface:OpenUI("MessageBoxFrame", "miniui/miniworld/ugc_MessageBoxFrame", "MessageBoxFrameAutoGen", param)
    local autogen = GetInst("MiniUIManager"):GetUI("MessageBoxFrameAutoGen")
    if autogen and autogen.ctrl then
      return autogen.ctrl
    end
  end
  return nil
end

function MessageBoxFrameMgr:CloseUI()
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    getglobal("MessageBoxFrame"):Hide()
    return
  end
  GetInst("MiniUIManager"):CloseUI("MessageBoxFrameAutoGen")
  self.frameLevel = nil
  GetInst("MiniUIManager"):PopUIViewHistory("MessageBoxFrame")
end

function MessageBoxFrameMgr:IsShown()
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return getglobal("MessageBoxFrame"):IsShown()
  end
  return GetInst("MiniUIManager"):IsShown("MessageBoxFrameAutoGen")
end

function MessageBoxFrameMgr:getWidgets(name)
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return {
      setText = function(self, text)
        name = name:gsub("messageBoxFrame", "MessageBoxFrame")
        local ui = getglobal(name)
        if ui then
          ui:SetText(text)
        end
      end
    }
  end
  local view = self:GetView()
  if view then
    return view.widgets[name]
  end
  return nil
end

function MessageBoxFrameMgr:GetView()
  local ctrl = self:GetCtrl()
  if ctrl and ctrl.view then
    return ctrl.view
  end
  return nil
end

function MessageBoxFrameMgr:SetClientString(str)
  self.clientString = str
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    getglobal("MessageBoxFrame"):SetClientString(str)
  end
end

function MessageBoxFrameMgr:GetClientString()
  if self.clientString then
    return self.clientString
  end
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return getglobal("MessageBoxFrame"):GetClientString()
  end
  return ""
end

function MessageBoxFrameMgr:SetClientUserData(indexInCpp, nData)
  local index = indexInCpp + 1
  if index < 1 or index > #self.clientUserData then
    return
  end
  self.clientUserData[index] = nData
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    getglobal("MessageBoxFrame"):SetClientUserData(indexInCpp, nData)
  end
end

function MessageBoxFrameMgr:GetClientUserData(indexInCpp)
  local index = indexInCpp + 1
  if index < 1 or index > #self.clientUserData then
    return 0
  end
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return getglobal("MessageBoxFrame"):GetClientUserData(indexInCpp)
  end
  return self.clientUserData[index]
end

function MessageBoxFrameMgr:SetClientUserDataLL(index, nData)
  self.clientUserDataLL = nData
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    getglobal("MessageBoxFrame"):SetClientUserDataLL(index, nData)
  end
end

function MessageBoxFrameMgr:GetClientUserDataLL(index)
  if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
    return getglobal("MessageBoxFrame"):GetClientUserDataLL(index)
  end
  return self.clientUserDataLL
end

function MessageBoxFrameMgr:SetFrameLevel(nLevel)
  local ctrl = self:GetCtrl()
  if ctrl then
    ctrl.view.root:SetFrameLevel(nLevel)
  else
    self.frameLevel = nLevel
  end
end

function MessageBoxFrameMgr:PackCallBackInThreadPool(callback)
  if "function" == type(callback) then
    local oldCallback = callback
    
    function callback(...)
      if threadpool.running then
        oldCallback(...)
      else
        local inArgs = {
          ...
        }
        threadpool:work(function()
          oldCallback(unpack(inArgs))
        end)
      end
    end
  end
  return callback
end

function MessageBoxFrameMgr:AdaptRichText(obj, txt)
  if obj then
    obj:setSingleLine(true)
    obj:setAutoSize(1)
    obj:setText(txt)
    local lineWidth = 530
    if lineWidth < obj:getWidth() then
      obj:setSingleLine(false)
      obj:setAutoSize(2)
      obj:setWidth(lineWidth)
    end
  end
end

function MessageBoxFrameMgr:MessageBox(type, note, callback, callback_data, anywhere_hide, countdown, isCanClose, closeCallback, desc1, isNoteAlignCenter)
  if type > #t_type then
    return
  end
  local cfgs = t_type[type]
  if type == 16 then
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_EXIT", "-", "view")
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_EXIT", "continue", "view")
    standReportEvent("38", "NEWPLAYER_TEACHINGMAP_EXIT", "exit", "view")
  end
  if anywhere_hide then
    self.ClickAnyWhereHide = anywhere_hide
  end
  local t_MessageBoxBtnCD = self.t_MessageBoxBtnCD
  t_MessageBoxBtnCD.left = nil
  t_MessageBoxBtnCD.center = nil
  t_MessageBoxBtnCD.right = nil
  self.MessageBox_closeCallback = self:PackCallBackInThreadPool(closeCallback)
  if countdown then
    if countdown.leftTime then
      t_MessageBoxBtnCD.left = {
        time = countdown.leftTime,
        text = ""
      }
    end
    if countdown.centerTime then
      t_MessageBoxBtnCD.center = {
        time = countdown.centerTime,
        text = ""
      }
    end
    if countdown.rightTime then
      t_MessageBoxBtnCD.right = {
        time = countdown.rightTime,
        text = ""
      }
    end
  end
  if not self:IsShown() then
    self:OpenUI()
  end
  local ctrl = self:GetCtrl()
  if not ctrl then
    return
  end
  if self.frameLevel then
    ctrl.view.root:SetFrameLevel(self.frameLevel)
    self.frameLevel = nil
  end
  local MessageBoxFrameDesc = self:getWidgets("messageBoxFrameDesc")
  local MessageBoxFrameDesc1 = self:getWidgets("messageBoxFrameDesc1")
  self:SetClientString("")
  MessageBoxFrameDesc:setText("")
  MessageBoxFrameDesc1:setText("")
  self.MessageBox_Callback = self:PackCallBackInThreadPool(callback)
  self.MessageBox_CallbackData = callback_data
  local MessageBoxFrameLeftBtn = self:getWidgets("messageBoxFrameLeftBtn")
  local MessageBoxFrameRightBtn = self:getWidgets("messageBoxFrameRightBtn")
  local MessageBoxFrameCenterBtn = self:getWidgets("messageBoxFrameCenterBtn")
  if cfgs.leftNameId ~= nil then
    local text = GetS(cfgs.leftNameId)
    self:GetView():SetBtnTxt(MessageBoxFrameLeftBtn, true, GenerateUBBStr(text))
    if t_MessageBoxBtnCD.left then
      t_MessageBoxBtnCD.left.text = text
    end
  else
    self:GetView():SetBtnTxt(MessageBoxFrameLeftBtn, false)
  end
  if cfgs.rightNameId ~= nil then
    local text = GetS(cfgs.rightNameId)
    self:GetView():SetBtnTxt(MessageBoxFrameRightBtn, true, GenerateUBBStr(text))
    if t_MessageBoxBtnCD.right then
      t_MessageBoxBtnCD.right.text = text
    end
  else
    self:GetView():SetBtnTxt(MessageBoxFrameRightBtn, false)
  end
  if cfgs.centerNameId ~= nil or cfgs.centerName then
    local text = ""
    if cfgs.centerNameId then
      text = GetS(cfgs.centerNameId)
    else
      text = cfgs.centerName or text
    end
    self:GetView():SetBtnTxt(MessageBoxFrameCenterBtn, true, GenerateUBBStr(text))
    if t_MessageBoxBtnCD.center then
      t_MessageBoxBtnCD.center.text = text
    end
  else
    self:GetView():SetBtnTxt(MessageBoxFrameCenterBtn, false)
  end
  local closeBtn = self:getWidgets("messageBoxFrameCloseBtn")
  if isCanClose then
    closeBtn:setVisible(true)
  else
    closeBtn:setVisible(false)
  end
  self:AdaptRichText(MessageBoxFrameDesc, GenerateUBBStr(note))
  MessageBoxFrameDesc:setColor({
    r = 81,
    g = 78,
    b = 69
  })
  if desc1 then
    self:AdaptRichText(MessageBoxFrameDesc1, GenerateUBBStr(desc1))
    MessageBoxFrameDesc1:setColor({
      r = 81,
      g = 78,
      b = 69
    })
    MessageBoxFrameDesc1:setVisible(true)
  else
    MessageBoxFrameDesc1:setVisible(false)
  end
  MessageBoxFrameDesc:setVisible(true)
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("MessageBoxFrame", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        local mgr = GetInst("MessageBoxFrameMgr")
        if mgr:GetClientString() == "\228\184\138\228\188\160\229\156\176\229\155\190\229\136\155\229\187\186\229\164\154\228\186\186\230\136\191\233\151\180" then
          if GetIsUploading and GetIsUploading() then
            CancleMapUpload()
          else
            mgr:CloseUI()
          end
        else
          mgr:CloseUI()
        end
      end
    }, true, true)
  end
  if isNoteAlignCenter then
    MessageBoxFrameDesc:setVisible(false)
  else
    MessageBoxFrameDesc:setVisible(true)
  end
  if type == 69 then
    self.CameraViewMsgBoxRightBtnNotClicked = true
  end
end
