local BGMusicCtrl = Class("BGMusicCtrl", ClassList.UIBaseCtrl)

function BGMusicCtrl:Create(param)
  return ClassList.BGMusicCtrl.new(param)
end

function BGMusicCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.musicList = {
    9,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    48
  }
end

function BGMusicCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.view:OptionMusicShow(self.define.musicList)
end

function BGMusicCtrl:CloseBtnClicked()
  self:Close()
end

function BGMusicCtrl:Close()
  GetInst("UIManager"):Close("BGMusic")
end

function BGMusicCtrl:OptionMusicClicked()
  local indexId = this:GetClientID()
  local indexId = this:GetClientID()
  local ruleId = 25
  local curOpId = self.define.musicList[indexId]
  CurWorld:setGameRule(ruleId, curOpId, 0)
  self:Close()
end
