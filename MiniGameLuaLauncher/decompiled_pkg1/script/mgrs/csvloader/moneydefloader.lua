MoneyDefLoader = {filename = "money_def"}

function MoneyDefLoader.OnParse(csvData, dataTable)
  local lineNum = csvData:GetNumLines()
  if 0 < lineNum then
    for i = 1, lineNum do
      local data = {
        ID = tonumber(csvData:GetString(i, "ID")),
        icon = csvData:GetString(i, "icon"),
        name = csvData:GetString(i, "name"),
        desc = csvData:GetString(i, "desc")
      }
      if data.ID and data.ID ~= 0 then
        dataTable[data.ID] = data
      end
    end
  end
end

local register = false

function MoneyDefLoader.GetDefByID(id)
  if not register then
    register = true
    CsvLoader.RegisterCsv(MoneyDefLoader.filename, MoneyDefLoader.OnParse)
  end
  local dataTable = CsvLoader.GetData(MoneyDefLoader.filename)
  if dataTable then
    return dataTable[tonumber(id)]
  end
  return nil
end

function MoneyDefLoader.GetFullPathOfIcon(icon)
  if icon then
    return "items/" .. icon .. ".png"
  end
  return ""
end

function MoneyDefLoader.GetFullPathOfIconByID(id)
  local data = MoneyDefLoader.GetDefByID(id)
  if data and data.icon then
    return MoneyDefLoader.GetFullPathOfIcon(data.icon)
  end
  return ""
end
