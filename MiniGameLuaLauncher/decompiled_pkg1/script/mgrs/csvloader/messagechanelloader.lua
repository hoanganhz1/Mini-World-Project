local MessageChanelLoader = Class("MessageChanelLoader")
local instance

function MessageChanelLoader:GetInst()
  if instance == nil then
    instance = ClassList.MessageChanelLoader.instance()
  end
  return instance
end

function MessageChanelLoader:Init()
  print("MessageChanelLoader:Init")
  self.titleLine = {
    "id",
    "name",
    "type",
    "sort",
    "sub",
    "hide"
  }
  self.valueTypeMark = {
    id = "number",
    type = "number",
    sort = "number",
    hide = "number"
  }
  self.sortKey = "id"
  self.EmptyIsNilKeyList = {
    "ABKey",
    "apiids",
    "countrys",
    "langs",
    "version_min",
    "version_max"
  }
  self.filename = "MessageChanelDef"
  CsvLoader.RegisterCsv(self.filename, function(csvdata, datatable)
    self:OnParse(csvdata, datatable)
  end)
end

function MessageChanelLoader:OnParse(csvdata, datatable)
  local lines = csvdata:GetNumLines()
  if lines <= 0 then
    DebugCsvLoaderLog("\230\178\161\230\156\137\229\143\175\232\167\163\230\158\144\231\154\132\229\134\133\229\174\185")
    return
  end
  for i = 1, lines do
    local data = {}
    for _, colName in ipairs(self.titleLine) do
      local str = csvdata:GetString(i, colName)
      if str then
        data[colName] = str
      end
    end
    if next(data) then
      CsvLoader.TransSpecValueType(data, self.valueTypeMark)
      CsvLoader.SetEmptyStringValueToNil(data, self.EmptyIsNilKeyList)
      datatable[data.id] = CsvLoader.ReadOnly(data)
    end
  end
end

function MessageChanelLoader:GetData()
  return CsvLoader.GetData(self.filename)
end
