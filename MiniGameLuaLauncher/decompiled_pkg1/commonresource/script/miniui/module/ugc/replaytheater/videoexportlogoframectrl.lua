local VideoExportLogoFrameCtrl = Class("VideoExportLogoFrameCtrl", ClassList.UIBaseCtrl)

function VideoExportLogoFrameCtrl:Create(param)
  return ClassList.VideoExportLogoFrameCtrl.new(param)
end

function VideoExportLogoFrameCtrl:Init(param)
  self.super:Init(param)
end

function VideoExportLogoFrameCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
end

function VideoExportLogoFrameCtrl:OnShow(worldDesc)
  self.worldDesc = worldDesc
  self:Refresh()
end

function VideoExportLogoFrameCtrl:Refresh()
  if not self.worldDesc then
    return
  end
  self.view:Refresh()
  local lang = get_game_lang()
  if lang == 0 or lang == 2 then
    self.widgets.playerLogo:setIcon("ui://ugc_replayTheaterFrame/fxjm_logo")
  else
    self.widgets.playerLogo:setIcon("ui://ugc_replayTheaterFrame/fxjm_logo2")
  end
  local worldDesc = self.worldDesc
  local filtStr = DefMgr:filterString(AccountManager:getNickName())
  self.widgets.videoAuthor:setText(GetS(7563) .. filtStr)
  self.widgets.uin1:setText(GetS(359) .. GetMyUin())
  self.widgets.mapeoAuthor:setText(GetS(7564) .. worldDesc.realNickName)
  self.widgets.uin2:setText(GetS(359) .. worldDesc.realowneruin)
end

function VideoExportLogoFrameCtrl:Reset()
  self.view:Reset()
end

function VideoExportLogoFrameCtrl:onRemove()
end

function VideoExportLogoFrameCtrl:GetEvents()
  local events = {}
  return events
end
