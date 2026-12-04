local ExitGameMenuInterface = Class("ExitGameMenuInterface")
local instance

function ExitGameMenuInterface:GetInst()
  if instance == nil then
    instance = ClassList.ExitGameMenuInterface.instance()
  end
  return instance
end

function ExitGameMenuInterface:SetMapInfo(fromid)
  self.fromid = fromid
end

function ExitGameMenuInterface:StartCreateCloud()
  if self.fromid then
    self.preEnterMainMenuBy = EnterMainMenuInfo.EnterMainMenuBy
    SetEnterMainMenuBy("CreatePersonalCloud")
    ShowLoadingFrame(GetS(4889), 5)
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  end
end

function ExitGameMenuInterface:CreatePersonalCloud(callback)
  if self.fromid then
    threadpool:work(function()
      local spData = {outtime = 15, forceQuickUpCSRoom = true}
      local result, tips = GetInst("RoomService"):ReqCreatePersonalQuickupCSRoom(self.fromid, spData)
      if callback then
        callback(result, tips, self.preEnterMainMenuBy)
      end
      self.preEnterMainMenuBy = nil
    end)
  elseif callback then
    callback(false)
  end
end

function ExitGameMenuInterface:ShowExit()
  if RentPermitCtrl:IsQuickUpRentDebugRoom() then
    local content = GetS(28793)
    local roomName = RentPermitCtrl:GetRoomName()
    if roomName and roomName ~= "" then
      content = string.format([[
%s:%s
%s]], GetS(28794), DefMgr:filterString(roomName), content)
    end
    GetInst("MessageBoxInterface"):dualBtnBoxWithTitle(GetS(28795), content, nil, GetS(12611), function(userData, btnType)
      if btnType == 1 then
        if SocialRoomMatchService:IsPartyGameMatching() then
          SocialRoomMatchService:CancelMatch(function()
            GoToMainMenu()
          end)
        else
          GoToMainMenu()
        end
      end
    end)
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    local content = GetS(28606)
    GetInst("MessageBoxInterface"):dualBtnBoxWithTitle(GetS(28795), content, nil, GetS(12611), function(userData, btnType)
      if btnType == 1 then
        if SocialRoomMatchService:IsPartyGameMatching() then
          SocialRoomMatchService:CancelMatch(function()
            GoToMainMenu()
          end)
        else
          GoToMainMenu()
        end
      end
    end)
    return
  end
  if ns_version and ns_version.new_exitGame then
    GetInst("BattleEndFriendListGData"):CacheGamePlayMatesWithSelf()
    if ns_version.new_exitGame.newexitGame_look == 1 and ClientCurGame and ClientCurGame:isInGame() then
      local para = {}
      para.isshownew = self:IsShowNewthumb()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_exitgamemenu"
      })
      local mode = GetInst("BattleEndFriendListGData"):GetGameMode()
      if mode == 2 or mode == 3 or mode == 4 then
        para.playmateSwitch = true
        GetInst("MiniUIManager"):OpenUI("ExitGameMenuMultiPlayer", "miniui/miniworld/ExitGameMenu", "ExitGameMenuAutoGen", para)
      else
        GetInst("MiniUIManager"):OpenUI("ExitGameMenu", "miniui/miniworld/ExitGameMenu", "ExitGameMenuAutoGen", para)
      end
      return
    end
  end
  getglobal("SetMenuFrame"):Show()
end

function ExitGameMenuInterface:IsShowNewthumb()
  local ret = false
  if ABTestMgr.IsABHitExpAccount and ABTestMgr.IsABHitExpAccount("exp_xqy_hdq_ray_01") then
    ret = true
  end
  return ret
end
