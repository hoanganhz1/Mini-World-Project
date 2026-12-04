local bpIds = {
  {
    id = 11104,
    res = "bp10000713891688542877"
  },
  {
    id = 11105,
    res = "bp10000713891688543632"
  },
  {
    id = 11106,
    res = "bp10000713891688544029"
  },
  {
    id = 11107,
    res = "bp10000713891688544142"
  },
  {
    id = 11108,
    res = "bp10000713891688544231"
  },
  {
    id = 11109,
    res = "bp10000713891689593349"
  },
  {
    id = 11110,
    res = "bp10000713891689593571"
  },
  {
    id = 11111,
    res = "bp10000713891689594032"
  },
  {
    id = 11112,
    res = "bp10000713891689594109"
  },
  {
    id = 11113,
    res = "bp10000713891689594318"
  }
}

function GetBuilderPrint()
  local ret = ""
  for k, v in pairs(bpIds) do
    ret = ret + v.res + ","
  end
  return ret
end

function GetBuilderPrintFileName(id)
  for k, v in pairs(bpIds) do
    if v.id == id then
      return v.res
    end
  end
  return ""
end
