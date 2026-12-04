local PopularRecommendModel = Class("PopularRecommendModel", ClassList.UIBaseModel)

function PopularRecommendModel:Create(param)
  return ClassList.PopularRecommendModel.new(param)
end

function PopularRecommendModel:Init()
  self.data.mapsList = {}
  self.data.configList = {}
  self.data.localConfig = {}
  self.data.todayHide = false
  self.data.muiltiPicture_url = ""
  self.data.galleryPicture_url = ""
  self.data.cd = 0
  self.data.push_times = 0
  self.data.need_close = false
end

function PopularRecommendModel:SetMapsList(data)
  self.data.mapsList = data
end

function PopularRecommendModel:GetMapsList()
  return self.data.mapsList
end

function PopularRecommendModel:GetMapsIDArray()
  local array = ""
  for index, value in ipairs(self.data.mapsList) do
    if 1 < index then
      array = array .. "_"
    end
    array = array .. value
  end
  return array
end

function PopularRecommendModel:GetMapsDataByIndex(index)
  return self.data.mapsList[index]
end

function PopularRecommendModel:SetConfigList(configList)
  self.data.configList = configList
end

function PopularRecommendModel:GetConfigList()
  return self.data.configList
end

function PopularRecommendModel:SetLocalConfig(localConfig)
  self.data.localConfig = localConfig
end

function PopularRecommendModel:GetLocalConfig()
  return self.data.localConfig
end

function PopularRecommendModel:GetMultiUrl()
  return self.data.muiltiPicture_url
end

function PopularRecommendModel:GetMiniUrl()
  return self.data.galleryPicture_url
end

function PopularRecommendModel:InitConfigList()
  if ns_data and ns_data.room_topic then
    for k, v in ipairs(ns_data.room_topic) do
      local param = self:GetIncomingParam()
      local key = param.type or "survival_map"
      local data = v[key]
      if data then
        local lang = get_game_lang()
        if data.muiltiPicture_url then
          self.data.muiltiPicture_url = data.muiltiPicture_url
        else
          self.data.muiltiPicture_url = ""
        end
        if data.galleryPicture_url then
          self.data.galleryPicture_url = data.galleryPicture_url
        else
          self.data.galleryPicture_url = ""
        end
        if data.cd then
          self.data.cd = data.cd
        end
        if data.push_times then
          self.data.push_times = data.push_times
        end
        if check_apiid_ver_conditions(data) then
          do
            local listName = "map_list_"
            for i = 1, 16 do
              local map_list = data[listName .. i]
              if Check_IP(map_list) and map_list.map and Check_CreateDays(map_list) then
                for k, v in ipairs(map_list.map) do
                  local canInsert = true
                  for j = 1, #self.data.configList do
                    if v == self.data.configList[j] then
                      canInsert = false
                      break
                    end
                  end
                  if canInsert then
                    table.insert(self.data.configList, v)
                  end
                end
              end
            end
            self.data.localConfig = data[listName .. lang]
            if #self.data.configList == 0 and data[listName .. lang] and data[listName .. lang].gallery == 0 then
              self.data.configList = data[listName .. lang].map
            end
          end
          break
        end
        self.data.need_close = true
        break
      end
    end
  end
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
    return
  end
end

function PopularRecommendModel:SortMapList()
  self.data.mapsList = {}
  if self.data.localConfig.gallery == 1 then
    local commendlist = GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType)
    if commendlist then
      for i = 1, #commendlist do
        local canInsert = true
        for j = 1, #self.data.configList do
          if commendlist[i] == self.data.configList[j] then
            canInsert = false
            break
          end
        end
        if canInsert then
          table.insert(self.data.configList, commendlist[i])
        end
      end
    end
  end
  local isInsert = true
  if #self.data.configList > self.define.MaxMapCount then
    while #self.data.mapsList < self.define.MaxMapCount do
      local random = math.random(1, #self.data.configList)
      for j = 1, #self.data.mapsList do
        if self.data.mapsList[j] == self.data.configList[random] then
          isInsert = false
          break
        end
      end
      if isInsert then
        table.insert(self.data.mapsList, self.data.configList[random])
      end
      if #self.data.mapsList == #self.data.configList then
        break
      end
      isInsert = true
    end
  else
    self.data.mapsList = self.data.configList
  end
  
  local function callback(maps, userdata)
    GetInst("UIManager"):GetCtrl("PopularRecommend"):UpdateListView()
  end
  
  ReqMapInfo(self.data.mapsList, callback, GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType), {"normal", "select"})
end

function PopularRecommendModel:IsNeedClose()
  return self.data.need_close
end
