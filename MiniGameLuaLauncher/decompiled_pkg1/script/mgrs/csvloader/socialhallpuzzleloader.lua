local SocialHallPuzzleLoader = Class("SocialHallPuzzleLoader")
local titleLine = {
  "ID",
  "Position",
  "ImgUrl",
  "ImgMd5",
  "GreyImgUrl",
  "GreyMd5"
}
local valueMask = {"ID", "Position"}
local fileName = "SocialHallPuzzleDef"

function SocialHallPuzzleLoader:LoadCsv()
  CsvLoader.RegisterCsv(fileName, cc.handler(self, self.OnPrase))
end

function SocialHallPuzzleLoader:OnPrase(csvData, dataTable)
  local lineNum = csvData:GetNumLines()
  if 0 < lineNum then
    for i = 1, lineNum do
      local data = {}
      for _, colName in ipairs(titleLine) do
        local str = csvData:GetString(i, colName)
        if str then
          data[colName] = str
        end
      end
      if next(data) then
        CsvLoader.TransSpecValueType(data, valueMask)
        CsvLoader.SetEmptyStringValueToNil(data, titleLine)
        table.insert(dataTable, data)
      end
    end
  end
end

function SocialHallPuzzleLoader:GetData()
  return CsvLoader.GetData(fileName)
end

if not _G.SocialHallPuzzleLoader then
  _G.SocialHallPuzzleLoader = SocialHallPuzzleLoader.new()
  _G.SocialHallPuzzleLoader:LoadCsv()
end
