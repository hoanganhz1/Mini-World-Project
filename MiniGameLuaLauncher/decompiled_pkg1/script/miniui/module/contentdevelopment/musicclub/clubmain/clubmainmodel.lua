local clubMainModel = Class("clubMainModel", ClassList.UIBaseModel)

function clubMainModel:Create(param)
  return ClassList.clubMainModel.new(param)
end

clubMainActions = {
  SEQ_DANCE1,
  SEQ_DANCE2,
  SEQ_DANCE3,
  SEQ_DANCE4,
  SEQ_DANCE5
}

function clubMainModel:Init(param)
  self.super:Init(param)
  self.missSound = "sounds/music/note/bass2.ogg"
  self.clikedSound = "sounds/ui/info/crafting_success.ogg"
  self.combo30Effect = "scene_halo"
  self.crazyClikedEffect = "BUFF_ATTACK_1"
  self.top1Effect = "ball_goal"
  self.randMusic = {
    "sounds/music/loop/drum1.ogg",
    "sounds/music/loop/drum2.ogg",
    "sounds/music/loop/drum3.ogg",
    "sounds/music/loop/drum4.ogg"
  }
  self.crazyclikedSound = "sounds/ui/info/crafting_success.ogg"
  self.showFractionSound = "sounds/npc/task_complete.ogg"
  self.comboCount = 0
  self.perfectCount = 0
  self.crazyFraction = 0
  self.crazyCombo = 30
  self.comboCountAddFraction = 10
  self.crazyPerfect = 15
  self.noteLenth = 3
  self.fraction = 0
  self.ClubClikedType = {
    good = 1,
    great = 2,
    perfect = 3,
    miss = 4,
    nomal = 5
  }
  self.fraction = 0
  self.crazyFraction = 0
  self.comboCount = 0
  self.gmMode = "normal"
end

function clubMainModel:GetCrazyclikedSound()
  return self.crazyclikedSound
end

function clubMainModel:GetShowFractionSound()
  return self.showFractionSound
end

function clubMainModel:GetActions(i)
  return clubMainActions[i]
end

function clubMainModel:AddFraction(fraction)
  self.fraction = self.fraction + fraction
end

function clubMainModel:GetFraction()
  return self.fraction
end

function clubMainModel:ResetFraction()
  self.fraction = 0
end

function clubMainModel:ResetCrazyFraction()
  self.crazyFraction = 0
end

function clubMainModel:ResetCombox()
  self.comboCount = 0
end

function clubMainModel:CrazyFractionAdd()
  self.crazyFraction = self.crazyFraction + 10
end

function clubMainModel:GetCrazyFraction()
  return self.crazyFraction
end

function clubMainModel:GetCrazyCombo()
  return self.crazyCombo
end

function clubMainModel:GetCrazyPerfect()
  return self.crazyPerfect
end

function clubMainModel:GetCombox()
  return self.comboCount
end

function clubMainModel:ComboxAdd()
  self.comboCount = self.comboCount + 1
end

function clubMainModel:ResetPerfect()
  self.perfectCount = 0
end

function clubMainModel:PerfectAdd()
  self.perfectCount = self.perfectCount + 1
end

function clubMainModel:GetPerfect()
  return self.perfectCount
end

function clubMainModel:GetCombox()
  return self.comboCount
end

function clubMainModel:GetMisssSound()
  return self.missSound
end

function clubMainModel:GetClikedSound()
  return self.clikedSound
end

function clubMainModel:GetCombo30Effect()
  return self.combo30Effect
end

function clubMainModel:GetCrazyClikedEffect()
  return self.crazyClikedEffect
end

function clubMainModel:GetTop1Effect()
  return self.top1Effect
end

function clubMainModel:GetRandMusic(index)
  return self.randMusic[index]
end

function clubMainModel:GetGMMode()
  return self.gmMode
end

function clubMainModel:GetComboCountAddFraction()
  return self.comboCountAddFraction
end

function clubMainModel:SetGMMode(mode)
  self.gmMode = mode
end
