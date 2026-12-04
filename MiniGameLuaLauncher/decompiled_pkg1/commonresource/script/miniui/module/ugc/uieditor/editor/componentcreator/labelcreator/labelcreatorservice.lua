local LabelCreatorService = Class("LabelCreatorService")
local instance

function LabelCreatorService:GetInst()
  if instance == nil then
    instance = ClassList.LabelCreatorService.instance()
  end
  return instance
end

function LabelCreatorService:Init()
  self.imgDownTaskList = {}
end

function LabelCreatorService:GetPath()
  return "data/ugcres/uieditor/"
end

function LabelCreatorService:SetGloaderURL(gloader, url)
  if not gloader then
    return
  end
  if not url or type(url) ~= "string" or url == "" then
    return
  end
  local fileName = gFunc_getmd5(url) .. ".png"
  local filePath = self:GetPath() .. fileName
  gloader:setCustomData(url)
  if filePath and gFunc_isStdioFileExist(filePath) then
    gloader:setURL(filePath)
    return
  end
  if not self.imgDownTaskList[filePath] then
    self.imgDownTaskList[filePath] = {}
  end
  table.insert(self.imgDownTaskList[filePath], {gloader = gloader})
  GetInst("ResourceDataManager"):AddCommonDownloadQueue(self:GetPath(), fileName, url, false, {url = url}, function(val, item)
    if val == 0 and item then
      local fullPath = item.path .. item.fileName
      local taskList = self.imgDownTaskList[fullPath]
      if taskList then
        for _, task in ipairs(taskList) do
          if not tolua.isnull(task.gloader) and item.extra.url == task.gloader:getCustomData() and item.extra.url ~= nil then
            task.gloader:setURL(fullPath)
          end
        end
      end
    end
  end)
end
