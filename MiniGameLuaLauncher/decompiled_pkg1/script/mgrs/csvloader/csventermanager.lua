local CsvEnterManager = Class("CsvEnterManager")
local instance

function DebugCsvLoaderLog(...)
  MiniLog("CsvLoader_debug", ...)
end

function ErrorCsvLoaderLog(...)
  MiniLog("CsvLoader_debug Error!!!", ...)
end

gb_csvCfgEnterImageDownLoadPath = "data/http/photo/enterImage_"

function CsvEnterManager:GetInst()
  if instance == nil then
    instance = ClassList.CsvEnterManager.instance()
  end
  return instance
end

function CsvEnterManager:Init()
  self.csvFiles = {
    "homemodularity.csv"
  }
  self.enterConfigList = {
    {
      name = GameEnum.EnterModule.Homeland,
      cnName = "\229\174\182\229\155\173",
      csvLoaderName = "HomemodularityLoader",
      isEnable = true
    }
  }
  self.enterFitCfg = {}
end

function CsvEnterManager:CheckCsvConfig()
  for _, enterConfig in ipairs(self.enterConfigList) do
    if enterConfig.isEnable then
      DebugCsvLoaderLog("CheckCsvConfig enterConfig.csvLoaderName:", enterConfig.csvLoaderName)
      if GetInst(enterConfig.csvLoaderName) then
        local csvCfg = GetInst(enterConfig.csvLoaderName):GetData()
        self.enterFitCfg[enterConfig.name] = self:FindFitConfig(csvCfg)
      else
        ErrorCsvLoaderLog("GetInst ", enterConfig.csvLoaderName, "is nil")
      end
    end
  end
  DebugCsvLoaderLog("CheckCsvConfig finish :", table.tostring(self.enterFitCfg))
end

function CsvEnterManager:FindFitConfig(csvCfg)
  DebugCsvLoaderLog("FindFitConfig get_game_lang() :", get_game_lang())
  for i = #csvCfg, 1, -1 do
    local cfgData = csvCfg[i]
    if cfgData then
      if check_apiid_ver_conditions_shop(cfgData) then
        DebugCsvLoaderLog("CsvEnterManager:FindFitConfig fit ok", i, cfgData.ID)
        if cfgData.ABKey then
          local bTarget = ABTestMgr.IsABHitExpAccount(cfgData.ABKey)
          if bTarget then
            return cfgData
          else
            DebugCsvLoaderLog("CsvEnterManager:FindFitConfig not fit abtest", cfgData.ABKey)
            return csvCfg[1]
          end
        else
          return cfgData
        end
      else
        DebugCsvLoaderLog("CsvEnterManager:FindFitConfig not fit base cfg", table.tostring(cfgData))
      end
    end
  end
end

function CsvEnterManager:GetEnterFitCfg(enterName)
  return self.enterFitCfg[enterName]
end

function CsvEnterManager:GetEnterImage(enterName)
  if self.enterFitCfg[enterName] and self.enterFitCfg[enterName].TextureURL and self.enterFitCfg[enterName].TextureURL ~= "" then
    return self.enterFitCfg[enterName].TextureURL
  end
  return nil
end

function CsvEnterManager:SetEnterObjTexture(obj, enterName)
  local cfgTextureURL = self:GetEnterImage(enterName)
  if not cfgTextureURL then
    DebugCsvLoaderLog("CsvEnterManager:SetEnterObjTexture enterName is not legal", enterName)
    return
  end
  local filePath = g_photo_root .. getHttpUrlLastPart(cfgTextureURL) .. "_"
  
  local function SetObjTexture(imgObj, filePath)
    if imgObj.SetTexture then
      imgObj:SetTexture(filePath)
    elseif tolua.type(imgObj) == "miniui.GLoader" then
      imgObj:setURL(filePath)
    else
      DebugCsvLoaderLog("CsvEnterManager:SetEnterObjTexture obj not support")
    end
  end
  
  if gFunc_isStdioFileExist(filePath) then
    SetObjTexture(obj, filePath)
  else
    ns_http.func.downloadPng(cfgTextureURL, filePath, nil, nil, function()
      if gFunc_isStdioFileExist(filePath) then
        SetObjTexture(obj, filePath)
      end
    end)
  end
end
