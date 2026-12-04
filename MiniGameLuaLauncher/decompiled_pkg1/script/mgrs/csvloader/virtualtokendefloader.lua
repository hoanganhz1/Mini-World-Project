VirtualTokenDefLoader = {
  filename = "virtual_token_def"
}

function VirtualTokenDefLoader.OnParse(csvData, dataTable)
  local lineNum = csvData:GetNumLines()
  if 0 < lineNum then
    for i = 1, lineNum do
      local data = {
        ID = tonumber(csvData:GetString(i, "ID")),
        icon = csvData:GetString(i, "icon"),
        name = csvData:GetString(i, "name"),
        desc = csvData:GetString(i, "desc"),
        expire_time = tonumber(csvData:GetString(i, "expire_time"))
      }
      if data.ID and data.ID ~= 0 then
        dataTable[data.ID] = data
      end
    end
  end
end

local register = false

function VirtualTokenDefLoader.GetDefByID(id)
  if not register then
    register = true
    CsvLoader.RegisterCsv(VirtualTokenDefLoader.filename, VirtualTokenDefLoader.OnParse)
  end
  local dataTable = CsvLoader.GetData(VirtualTokenDefLoader.filename)
  if dataTable then
    return dataTable[tonumber(id)]
  end
  return nil
end

function VirtualTokenDefLoader.GetFullPathOfIcon(icon)
  if icon then
    return "items/" .. icon .. ".png"
  end
  return ""
end

function VirtualTokenDefLoader.GetFullPathOfIconByID(id)
  local data = VirtualTokenDefLoader.GetDefByID(id)
  if data and data.icon then
    return VirtualTokenDefLoader.GetFullPathOfIcon(data.icon)
  end
  return ""
end
