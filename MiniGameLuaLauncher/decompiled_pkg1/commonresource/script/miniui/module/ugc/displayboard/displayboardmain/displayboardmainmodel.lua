local DisplayBoardMainModel = Class("DisplayBoardMainModel", ClassList.UIBaseModel)

function DisplayBoardMainModel:Create(param)
  return ClassList.DisplayBoardMainModel.new(param)
end

function DisplayBoardMainModel:Init(param)
  self.data.stringEnum = {}
  self.data.stringEnum.PIC_STR = GetS(111914)
  self.data.stringEnum.VIDEO_STR = "\229\186\159\229\188\131\231\154\132\230\151\167\232\167\134\233\162\145"
  self.data.stringEnum.UI_STR = GetS(111916)
  self.data.stringEnum.AIQIYI_STR = GetS(111930)
  self.data.stringEnum.VIDEOEX_STR = GetS(14552)
  self.data.stringEnum.VIDEOLOCALEX_STR = GetS(111915)
  self.data.stringEnum.NETVIDEO_STR = GetS(14558)
  self.data.stringEnum.FILL_STR = GetS(111917)
  self.data.stringEnum.FIX_STR = GetS(111918)
  self.data.stringEnum.STRETCH_STR = GetS(111919)
  self.data.stringEnum.CENTER_STR = GetS(111921)
  self.data.stringEnum.VIDEO_PLAY_LOOP = GetS(14556)
  self.data.stringEnum.VIDEO_PLAY_SINGLE = GetS(14557)
  self.data.boardTypeTable = {
    self.data.stringEnum.PIC_STR
  }
  self.data.typeDropdownTitleIndexMapping = {
    self.data.stringEnum.PIC_STR,
    self.data.stringEnum.VIDEO_STR,
    self.data.stringEnum.UI_STR,
    self.data.stringEnum.AIQIYI_STR,
    self.data.stringEnum.VIDEOEX_STR,
    self.data.stringEnum.VIDEOLOCALEX_STR,
    self.data.stringEnum.NETVIDEO_STR
  }
  self.data.fillTypeTitle = {
    self.data.stringEnum.FILL_STR,
    self.data.stringEnum.FIX_STR,
    self.data.stringEnum.STRETCH_STR,
    self.data.stringEnum.CENTER_STR
  }
  self.data.videoPlayTypeTitle = {
    self.data.stringEnum.VIDEO_PLAY_LOOP,
    self.data.stringEnum.VIDEO_PLAY_SINGLE
  }
  self.data.BOARDTYPE = {
    TEXTURE = 1,
    VEDIO = 2,
    UI = 3,
    GLOADER = 4,
    VEDIOEX = 5,
    VEDIOLOCALEX = 6,
    NETVIDEO = 7,
    AIQIYI = 8
  }
  self.data.VIDEOTYPE = {LOCAL = 1, AIQIYI = 2}
  self.data.FILLTYPE = {
    FIT_MAX = 1,
    FIT_MIN = 2,
    FULL = 3,
    STATIC = 4
  }
  self.data.LONGPRESSBTNTYPE = {
    NONE = 0,
    ALPHA_ADD = 1,
    ALPHA_SUB = 2,
    POS_X_ADD = 3,
    POS_X_SUB = 4,
    POS_Y_ADD = 5,
    POS_Y_SUB = 6,
    POS_Z_ADD = 7,
    POS_Z_SUB = 8,
    ROTATION_X_ADD = 9,
    ROTATION_X_SUB = 10,
    ROTATION_Y_ADD = 11,
    ROTATION_Y_SUB = 12,
    ROTATION_Z_ADD = 13,
    ROTATION_Z_SUB = 14,
    SIZE_WIDTH_ADD = 15,
    SIZE_WIDTH_SUB = 16,
    SIZE_HEIGHT_ADD = 17,
    SIZE_HEIGHT_SUB = 18
  }
  self.data.schedulerKey = nil
  self.data.isLongPress = false
  self.data.pressTime = 0
  self.data.addedValue = 0
  self.data.diffValue = 0
  self.data.longPressBtnType = self.data.LONGPRESSBTNTYPE.NONE
end

function DisplayBoardMainModel:SetAddedValue(addedValue)
  if type(addedValue) ~= "number" then
    return
  end
  self.data.addedValue = addedValue
end

function DisplayBoardMainModel:SetDiffValue(diffValue)
  if type(diffValue) ~= "number" then
    return
  end
  self.data.diffValue = diffValue
end

function DisplayBoardMainModel:SetLongPressBtnType(btnType)
  if type(btnType) ~= "number" then
    return
  end
  if btnType < self.data.LONGPRESSBTNTYPE.ALPHA_ADD or btnType > self.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_SUB then
    return
  end
  self.data.longPressBtnType = btnType
end

function DisplayBoardMainModel:GetLongPressBtnType()
  return self.data.longPressBtnType
end

function DisplayBoardMainModel:UpdatBoardTypeTable(isAddVideo, isAddAiqiyi, isAddSoundNet)
  isAddVideo = isAddVideo or false
  isAddAiqiyi = isAddAiqiyi or false
  isAddSoundNet = isAddSoundNet or false
  self.data.boardTypeTable = {}
  table.insert(self.data.boardTypeTable, self.data.stringEnum.PIC_STR)
  if isAddVideo then
    table.insert(self.data.boardTypeTable, self.data.stringEnum.VIDEOLOCALEX_STR)
    table.insert(self.data.boardTypeTable, self.data.stringEnum.NETVIDEO_STR)
  end
  if isAddAiqiyi then
    table.insert(self.data.boardTypeTable, self.data.stringEnum.AIQIYI_STR)
  end
  if isAddSoundNet then
    table.insert(self.data.boardTypeTable, self.data.stringEnum.VIDEOEX_STR)
  end
end

function DisplayBoardMainModel:GetBoardTypeSelectIndexMapping(boardtype, videoType)
  if boardtype < self.data.BOARDTYPE.TEXTURE or boardtype > self.data.BOARDTYPE.AIQIYI then
    return -1
  end
  if videoType < self.data.VIDEOTYPE.LOCAL or videoType > self.data.VIDEOTYPE.AIQIYI then
    return -1
  end
  local searchTxt = ""
  if boardtype == self.data.BOARDTYPE.TEXTURE then
    return 0
  elseif boardtype == self.data.BOARDTYPE.VEDIO and videoType == self.data.VIDEOTYPE.LOCAL then
    searchTxt = self.data.stringEnum.VIDEO_STR
  elseif boardtype == self.data.BOARDTYPE.VEDIO and videoType == self.data.VIDEOTYPE.AIQIYI then
    searchTxt = self.data.stringEnum.AIQIYI_STR
  elseif boardtype == self.data.BOARDTYPE.VEDIOEX then
    searchTxt = self.data.stringEnum.VIDEOEX_STR
  elseif boardtype == self.data.BOARDTYPE.VEDIOLOCALEX then
    searchTxt = self.data.stringEnum.VIDEOLOCALEX_STR
  elseif boardtype == self.data.BOARDTYPE.NETVIDEO then
    searchTxt = self.data.stringEnum.NETVIDEO_STR
  end
  for index, value in ipairs(self.data.boardTypeTable) do
    if value == searchTxt then
      return index - 1
    end
  end
  return -1
end

function DisplayBoardMainModel:GetFilltypeSelectIndexMapping(selectTitle)
  for index, value in ipairs(self.data.fillTypeTitle) do
    if value == selectTitle then
      return index
    end
  end
  return -1
end

function DisplayBoardMainModel:GetVideoPlayTypeSelectIndexMapping(selectTitle)
  for index, value in ipairs(self.data.videoPlayTypeTitle) do
    if value == selectTitle then
      return index
    end
  end
  return -1
end

function DisplayBoardMainModel:GetFillTypeTable()
  return self.data.fillTypeTitle
end

function DisplayBoardMainModel:GetVideoPlayTypeTable()
  return self.data.videoPlayTypeTitle
end

function DisplayBoardMainModel:GetBoardTypeTable()
  return self.data.boardTypeTable
end

function DisplayBoardMainModel:TypeDropDownTitleIndexMapping(title)
  local boardType
  if self.data.typeDropdownTitleIndexMapping[1] == title then
    boardType = self.data.BOARDTYPE.TEXTURE
  elseif self.data.typeDropdownTitleIndexMapping[2] == title then
    boardType = self.data.BOARDTYPE.VEDIO
  elseif self.data.typeDropdownTitleIndexMapping[3] == title then
    boardType = self.data.BOARDTYPE.UI
  elseif self.data.typeDropdownTitleIndexMapping[4] == title then
    boardType = self.data.BOARDTYPE.AIQIYI
  elseif self.data.typeDropdownTitleIndexMapping[5] == title then
    boardType = self.data.BOARDTYPE.VEDIOEX
  elseif self.data.typeDropdownTitleIndexMapping[6] == title then
    boardType = self.data.BOARDTYPE.VEDIOLOCALEX
  elseif self.data.typeDropdownTitleIndexMapping[7] == title then
    boardType = self.data.BOARDTYPE.NETVIDEO
  end
  return boardType
end

function DisplayBoardMainModel:GetDisplayBoardProperty()
  local param = self.data.incomingParam
  local displayBoardProperty
  if param and param[2] and param[2] > 0 then
    displayBoardProperty = TriggerObjLibMgr:GetDisplayBoardByUUID(param[2])
  end
  return displayBoardProperty
end

function DisplayBoardMainModel:GetVideoSwitch()
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_board_video, false)
  end
  return on
end

function DisplayBoardMainModel:GetAiqiyiSwitch()
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_board_iqiyi, false)
  end
  return on
end

function DisplayBoardMainModel:GetUiSwitch()
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_board_UI, false)
  end
  return on
end

function DisplayBoardMainModel:GetSoundNet()
  local on = true
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_board_sound, false)
  end
  return on
end
