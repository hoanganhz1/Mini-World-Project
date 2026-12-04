local MiniLobbyExModel = Class("MiniLobbyExModel", ClassList.UIBaseModel)

function MiniLobbyExModel:Create(param)
  return ClassList.MiniLobbyExModel.new(param)
end

function MiniLobbyExModel:Init()
  self.data.MiniLobbyEx_FirstShow = true
  self.data.enterRandomAnim = {
    {100108},
    {100108, 100140},
    {100108, 100140}
  }
  self.data.clickRandomAnim = {
    {100108},
    {
      100163,
      100140,
      100158,
      100131
    },
    {
      100163,
      100140,
      100158,
      100131,
      100155
    }
  }
  self.data.randomAnim = {
    {},
    {100130, 100163},
    {
      100108,
      100130,
      100163
    }
  }
  self.data.idleTimeMax = 30
  self.data.idleTimeMin = 20
  self.data.initModelViewAngle = 0
  self.data.changeAnimTotalTime = 0
  self.data.changeAnimCountdown = 0
  self.data.noticeMoveWidthTick = 2
  self.data.changeAnimOffsetTime = 3
  self.data.changeAnimLastClickTime = 0
  self.data.IsInitBirthSelectUI = false
  self.data.versionLoadChecked = false
  self.data.srcPackDownloadParam = {checkTime = 0, needCkeck = false}
  self.data.checkVipRewardInfoCountdown = 3
  self.data.checkVipRewardInfoTotalTime = 60
  self.data.noticeBoardSlowHideStart = false
  self.data.curRoleViewAnimSeqID = nil
end

function MiniLobbyExModel:IsFirstShowLobbyEx()
  return self.data.MiniLobbyEx_FirstShow
end

function MiniLobbyExModel:SetFirstShowLobbyExStatus(status)
  self.data.MiniLobbyEx_FirstShow = status
end

function MiniLobbyExModel:GetClickRandomAnim(typ)
  if #self.data.clickRandomAnim[typ] == 0 then
    return nil
  end
  local len = #self.data.clickRandomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.clickRandomAnim[typ][index]
end

function MiniLobbyExModel:GetRandomAnim(typ)
  if #self.data.randomAnim[typ] == 0 then
    return nil
  end
  local len = #self.data.randomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.randomAnim[typ][index]
end

function MiniLobbyExModel:GetEnterRandomAnim(typ)
  local len = #self.data.enterRandomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.enterRandomAnim[typ][index]
end

function MiniLobbyExModel:SetModelViewAngle(angle)
  self.data.initModelViewAngle = angle
end

function MiniLobbyExModel:GetModelViewAngle()
  return self.data.initModelViewAngle
end

function MiniLobbyExModel:ResetChangeAnimTotalTime()
  self.data.changeAnimTotalTime = math.random(self.data.idleTimeMin, self.data.idleTimeMax)
end

function MiniLobbyExModel:GetChangeAnimTotalTime()
  return self.data.changeAnimTotalTime
end

function MiniLobbyExModel:SetChangeAnimCountdown(countDown)
  self.data.changeAnimCountdown = countDown
end

function MiniLobbyExModel:UpdateChangeAnimCountdown(ts)
  self.data.changeAnimCountdown = self.data.changeAnimCountdown + ts
end

function MiniLobbyExModel:GetChangeAnimCountdown()
  return self.data.changeAnimCountdown
end

function MiniLobbyExModel:SetNoticeMoveWidthTick(moveWidthTick)
  self.data.noticeMoveWidthTick = moveWidthTick
end

function MiniLobbyExModel:GetNoticeMoveWidthTick()
  return self.data.noticeMoveWidthTick
end

function MiniLobbyExModel:GetChangeAnimOffsetTime()
  return self.data.changeAnimOffsetTime
end

function MiniLobbyExModel:SetChangeAnimLastClickTime(t)
  self.data.changeAnimLastClickTime = t
end

function MiniLobbyExModel:GetChangeAnimLastClickTime()
  return self.data.changeAnimLastClickTime
end

function MiniLobbyExModel:SetIsInitBirthSelectUI(isInit)
  self.data.IsInitBirthSelectUI = isInit
end

function MiniLobbyExModel:GetIsInitBirthSelectUI()
  return self.data.IsInitBirthSelectUI
end

function MiniLobbyExModel:SetVersionLoadChecked(value)
  self.data.versionLoadChecked = value
end

function MiniLobbyExModel:GetVersionLoadChecked()
  return self.data.versionLoadChecked
end

function MiniLobbyExModel:SetSrcPackDownloadParam(key, value)
  if self.data.srcPackDownloadParam[key] then
    self.data.srcPackDownloadParam[key] = value
  end
end

function MiniLobbyExModel:GetSrcPackDownloadParam(key)
  if self.data.srcPackDownloadParam[key] then
    return self.data.srcPackDownloadParam[key]
  end
end

function MiniLobbyExModel:SetcheckVipRewardInfoCountdown(value)
  self.data.checkVipRewardInfoCountdown = value
end

function MiniLobbyExModel:GetcheckVipRewardInfoCountdown()
  return self.data.checkVipRewardInfoCountdown
end

function MiniLobbyExModel:SetcheckVipRewardInfoTotalTime(value)
  self.data.checkVipRewardInfoTotalTime = value
end

function MiniLobbyExModel:GetcheckVipRewardInfoTotalTime()
  return self.data.checkVipRewardInfoTotalTime
end

function MiniLobbyExModel:SetNoticeBoardSlowHideStart(value)
  self.data.noticeBoardSlowHideStart = value
end

function MiniLobbyExModel:GetNoticeBoardSlowHideStart()
  return self.data.noticeBoardSlowHideStart
end

function MiniLobbyExModel:SetCurRoleViewAnimSeqID(value)
  self.data.curRoleViewAnimSeqID = value
end

function MiniLobbyExModel:GetCurRoleViewAnimSeqID()
  return self.data.curRoleViewAnimSeqID
end
