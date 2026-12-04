if not class then
  return
end
return class.define("UIService", {
  OnInit = function(self)
  end,
  list = function(self, opt)
    local list = {}
    local num = UIFrameMgr:GetFrameCount()
    for i = 0, num - 1 do
      local Frame = UIFrameMgr:GetFrameByIndex(i)
      if Frame:IsShown() or opt and opt == "all" then
        local Name = Frame:GetName()
        table.insert(list, Name)
      end
    end
    return ErrorCode.OK, list
  end,
  show = function(self, name)
    local ui = getglobal(name)
    if ui then
      ui:Show()
    end
  end,
  hide = function(self, name)
    if name then
      print("do hide:" .. name)
      local ui = getglobal(name)
      if ui then
        ui:Hide()
      end
    end
  end,
  reg = function(self, name)
  end,
  block = function(self, key)
  end,
  load = function(self, path)
  end,
  xmllist = function(self)
    return ErrorCode.OK, self.toload
  end,
  makedummy = function(self, name)
  end,
  setGBattleUI = function(self, name, value)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    if G_Battle_UI then
      if type(value) == "string" then
        value = ReplaceFilterString(value)
      end
      if name == "left_title" then
        if type(value) == "string" then
          G_Battle_UI.leftTitle.text = value
          return ErrorCode.OK
        end
      elseif name == "right_title" then
        if type(value) == "string" then
          G_Battle_UI.rightTitle.text = value
          return ErrorCode.OK
        end
      elseif name == "left_desc" then
        if type(value) == "string" then
          G_Battle_UI.leftDesc.text = value
          return ErrorCode.OK
        end
      elseif name == "left_little_desc" then
        if type(value) == "string" then
          G_Battle_UI.leftLittleDesc.text = value
          return ErrorCode.OK
        end
      elseif name == "right_little_desc" then
        if type(value) == "string" then
          G_Battle_UI.rightLittleDesc.text = value
          return ErrorCode.OK
        end
      elseif name == "battle_btn" then
        if type(value) == "boolean" then
          G_Battle_UI.battleBtn.isShow = value
          return ErrorCode.OK
        end
      elseif name == "result" then
        if type(value) == "boolean" then
          G_Battle_UI.result.isShow = value
          return ErrorCode.OK
        end
      elseif name == "result_bkg" then
        if type(value) == "boolean" then
          G_Battle_UI.resultBkg.isShow = value
          return ErrorCode.OK
        end
      elseif name == "reopen" and type(value) == "boolean" then
        G_Battle_UI.reopen.isShow = value
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  world2RadarPos = function(self, x, z)
    x = tonumber(x)
    z = tonumber(z)
    if ClientCurGame and x and z and ClientCurGame.world2RadarPos ~= nil then
      x = x * 100
      z = z * 100
      x, z = ClientCurGame:world2RadarPos(x, z)
      return ErrorCode.OK, x, z
    end
    return ErrorCode.FAILED, 0, 0
  end,
  world2RadarDist = function(self, length)
    length = tonumber(length)
    if ClientCurGame and length and ClientCurGame.world2RadarDist ~= nil then
      length = length * 100
      length = ClientCurGame:world2RadarDist(length)
      return ErrorCode.OK, length
    end
    return ErrorCode.FAILED, 0
  end,
  setMinimapRenderMode = function(self, mode)
    local modeid = tonumber(mode)
    if GetGameInfo() and modeid and GetGameInfo().SetMinimapRenderMode ~= nil then
      GetGameInfo():SetMinimapRenderMode(modeid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setShapeLine = function(self, uiname, p1x, p1y, p2x, p2y)
    if isTypeError("number", p1x, p1y, p2x, p2y) then
      return ErrorCode.FAILED
    end
    local ui = getglobal(uiname)
    if ui and ui.SetLine ~= nil then
      ui:SetLine(p1x, p1y, p2x, p2y)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setShapeCircle = function(self, uiname, x, y, radius)
    if isTypeError("number", x, y, radius) then
      return ErrorCode.FAILED
    end
    local ui = getglobal(uiname)
    if ui and ui.SetCircle ~= nil then
      ui:SetCircle(x, y, radius)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  ShowScreenEffect = function(self, type, isloop, incspeed, bshow)
    if bshow == nil then
      bshow = true or bshow
    end
    if bshow == false then
      InitScreenEffect()
      return ErrorCode.OK
    end
    if ShowScreenEffect ~= nil then
      ShowScreenEffect(type, isloop, incspeed)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  Print2Wnd = function(self, ...)
    local a = {
      ...
    }
    if scriptprintDataMgr then
      scriptprintDataMgr:AddLog("global", ...)
    end
    return ErrorCode.OK
  end,
  Print2WndWithTag = function(self, tag, ...)
    local a = {
      ...
    }
    if nil == a or nil == next(a) then
      local content = tag
      tag = "default"
      if scriptprintDataMgr then
        scriptprintDataMgr:AddLog(tag, content)
      end
    elseif scriptprintDataMgr then
      scriptprintDataMgr:AddLog(tag, ...)
    end
    return ErrorCode.OK
  end,
  InitPrintData = function(self)
    print("InitPrintData:")
    if scriptprintDataMgr then
      scriptprintDataMgr:Init()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
