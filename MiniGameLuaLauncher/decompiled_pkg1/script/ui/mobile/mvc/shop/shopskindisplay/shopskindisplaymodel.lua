local ShopSkinDisplayModel = Class("ShopSkinDisplayModel", ClassList.UIBaseModel)

function ShopSkinDisplayModel:Create(param)
  return ClassList.ShopSkinDisplayModel.new(param)
end

function ShopSkinDisplayModel:Init()
  self.data.isChanging = false
  self.data.isChanged = false
  self.data.changeId = 0
  self.data.changingTick = 0
  self.data.isSpliting = false
  self.data.isSplited = false
  self.data.skinVoiceIndex = 0
  self.data.skinVoiceList = {}
  self:ResetChangeSkinData()
end

function ShopSkinDisplayModel:IsChanged()
  return self.data.isChanged
end

function ShopSkinDisplayModel:SetChanged(isChanged)
  self.data.isChanged = isChanged
end

function ShopSkinDisplayModel:GetChangeId()
  return self.data.changeId
end

function ShopSkinDisplayModel:SetChangeId(changeId)
  self.data.changeId = changeId
end

function ShopSkinDisplayModel:IsChanging()
  return self.data.isChanging
end

function ShopSkinDisplayModel:SetChanging(isChanging)
  self.data.isChanging = isChanging
end

function ShopSkinDisplayModel:GetChangingTick()
  return self.data.changingTick
end

function ShopSkinDisplayModel:SetChangingTick(changingTick)
  self.data.changingTick = changingTick
end

function ShopSkinDisplayModel:GetMiniPoint()
  local miniPoint = AccountManager:getAccountData():getADPoint()
  if miniPoint and 0 < miniPoint then
    return miniPoint
  end
  return 0
end

function ShopSkinDisplayModel:IsSpliting()
  return self.data.isSpliting
end

function ShopSkinDisplayModel:SetSpliting(isSpliting)
  self.data.isSpliting = isSpliting
end

function ShopSkinDisplayModel:IsSplited()
  return self.data.isSplited
end

function ShopSkinDisplayModel:SetSplited(isSplited)
  self.data.isSplited = isSplited
end

function ShopSkinDisplayModel:ResetChangeSkinData()
  self.data.changeSkinList = nil
  self.data.currentChangeSkinIndex = 0
  self.data.currentPlayFaceIndex = 0
end

function ShopSkinDisplayModel:SetChangeSkinList(skinlist)
  self.data.changeSkinList = skinlist
end

function ShopSkinDisplayModel:GetChangeSkinList()
  return self.data.changeSkinList
end

function ShopSkinDisplayModel:GetChangeSkinIdByIndex(index)
  if index and 0 < index then
    return self.data.changeSkinList[index]
  end
  return nil
end

function ShopSkinDisplayModel:GetChangeSkinListCount()
  return #self.data.changeSkinList
end

function ShopSkinDisplayModel:SetCurentChangeSkinIndex(index)
  if index and 0 < index then
    self.data.currentChangeSkinIndex = index
  end
end

function ShopSkinDisplayModel:GetCurentChangeSkinIndex()
  return self.data.currentChangeSkinIndex
end

function ShopSkinDisplayModel:SetCurentPlayFaceIndex(index)
  if index and 0 < index then
    self.data.currentPlayFaceIndex = index
  end
end

function ShopSkinDisplayModel:GetCurentPlayFaceIndex()
  return self.data.currentPlayFaceIndex
end

function ShopSkinDisplayModel:GetCurentExclusiveAnimIndex()
  self.data.currentExclusiveIndex = self.data.currentExclusiveIndex or 0
  return self.data.currentExclusiveIndex
end

function ShopSkinDisplayModel:SetCurentExclusiveAnimIndex(index)
  self.data.currentExclusiveIndex = index
end

function ShopSkinDisplayModel:GetCurrentSummonIndex()
  self.data.currentSummonIndex = self.data.currentSummonIndex or 0
  return self.data.currentSummonIndex
end

function ShopSkinDisplayModel:SetCurrentSummonIndex(index)
  self.data.currentSummonIndex = index
end

function ShopSkinDisplayModel:ResetSkinVoiceList()
  self.data.skinVoiceIndex = 0
  self.data.skinVoiceList = {}
end

function ShopSkinDisplayModel:ScanSkinVoice(skinDef)
  self:ResetSkinVoiceList()
  if not skinDef then
    return
  end
  local list = {}
  local soundMaxNum = 8
  local soundPathTab = {
    skinDef.ShowSound,
    skinDef.IdleSound,
    skinDef.DeathSound,
    skinDef.SocialSound
  }
  for k, v in pairs(soundPathTab) do
    if v ~= "" then
      local tmp = string.gsub(v, "%.", "/")
      local prePath = "sounds/" .. tmp
      if gFunc_isFileExist(prePath .. ".ogg") then
        table.insert(list, prePath .. ".ogg")
      else
        for i = 1, soundMaxNum do
          if gFunc_isFileExist(prePath .. i .. ".ogg") then
            table.insert(list, prePath .. i .. ".ogg")
          else
            break
          end
        end
      end
    end
  end
  local num = #list
  math.randomseed(os.time())
  for i = num, 1, -1 do
    local index = math.random(1, num)
    list[i], list[index] = list[index], list[i]
  end
  self.data.skinVoiceList = list
end

function ShopSkinDisplayModel:GetSkinVoicePath()
  if not self.data.skinVoiceList or #self.data.skinVoiceList < 1 then
    return ""
  end
  self.data.skinVoiceIndex = self.data.skinVoiceIndex + 1
  if self.data.skinVoiceIndex > #self.data.skinVoiceList then
    self.data.skinVoiceIndex = 1
  end
  return self.data.skinVoiceList[self.data.skinVoiceIndex]
end
