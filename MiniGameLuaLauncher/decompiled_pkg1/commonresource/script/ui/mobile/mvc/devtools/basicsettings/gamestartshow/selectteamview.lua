local SelectTeamView = Class("SelectTeamView", ClassList.UIBaseView)

function SelectTeamView:Create(param)
  return ClassList.SelectTeamView.new(param)
end

function SelectTeamView:SetTeamChoiceNum(id, num, maxnum)
  getglobal("SelectTeamFrameListTeam" .. id .. "Num"):SetText(num .. "/" .. maxnum)
end

function SelectTeamView:ResetTeam(data)
  local totalWidth = 0
  local game_lang = 0
  for index, value in ipairs(data) do
    getglobal("SelectTeamFrameListTeam" .. index):Show()
    getglobal("SelectTeamFrameListTeam" .. index .. "Name"):SetText(value.name)
    game_lang = get_game_lang and get_game_lang()
    if game_lang == 0 then
      getglobal("SelectTeamFrameListTeam" .. index .. "Name"):SetWidth(35)
      getglobal("SelectTeamFrameListTeam" .. index .. "Name"):SetFontSize(34)
    else
      getglobal("SelectTeamFrameListTeam" .. index .. "Name"):SetWidth(100)
      getglobal("SelectTeamFrameListTeam" .. index .. "Name"):SetFontSize(26)
    end
    self:SetTeamChoiceNum(index, 0, value.playerNum)
    local color = self.define.defaultColor[value.teamId]
    getglobal("SelectTeamFrameListTeam" .. index .. "Normal"):SetColor(color.r, color.g, color.b)
    getglobal("SelectTeamFrameListTeam" .. index .. "PushedBG"):SetColor(color.r, color.g, color.b)
    getglobal("SelectTeamFrameListTeam" .. index):SetPoint("left", "SelectTeamFrameList", "left", totalWidth, 0)
    totalWidth = totalWidth + 40 + 110
  end
  getglobal("SelectTeamFrameList"):SetWidth(totalWidth)
  for index = #data + 1, 6 do
    getglobal("SelectTeamFrameListTeam" .. index):Hide()
  end
end

function SelectTeamView:SetTeamShow()
end

function SelectTeamView:InitData()
end

function SelectTeamView:SetTime(time)
  getglobal("SelectTeamFrameFooterTime"):SetText(GetS(34213, time))
end

function SelectTeamView:InitText()
  getglobal("SelectTeamFrameMask"):SetBlendAlpha(0.8)
end

function SelectTeamView:Init(param)
  self:InitText()
end
