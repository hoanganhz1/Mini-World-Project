if not class then
  return
end
class.define("TriggerTool", {
  constructor = function(self)
  end,
  getByteCount = function(self, byte)
    if 0 <= byte and byte <= 127 then
      return 1
    elseif 192 <= byte and byte <= 223 then
      return 2
    elseif 224 <= byte and byte <= 239 then
      return 3
    elseif 240 <= byte and byte <= 247 then
      return 4
    end
    return 1
  end,
  substring = function(self, content, startIdx, endIdx)
    if type(content) ~= "string" then
      return ""
    end
    local len = string.len(content)
    if len <= 0 then
      return ""
    end
    local count = 0
    local cur = 1
    local charArr = {}
    while len >= cur do
      local byteCount = self:getByteCount(string.byte(content, cur))
      count = count + 1
      charArr[count] = {
        cur,
        cur + byteCount - 1
      }
      cur = cur + byteCount
    end
    if 0 < endIdx and 0 < startIdx and endIdx < startIdx then
      startIdx, endIdx = endIdx, startIdx
    end
    if startIdx < 0 then
      startIdx = count + startIdx + 1
      if count < startIdx then
        startIdx = count or startIdx
      end
    elseif startIdx == 0 then
      startIdx = 1
    else
      startIdx = count < startIdx and count or startIdx
    end
    if endIdx < 0 then
      endIdx = count + endIdx + 1
      if count < endIdx then
        endIdx = count or endIdx
      end
    elseif endIdx == 0 then
      endIdx = 1
    else
      endIdx = count < endIdx and count or endIdx
    end
    startIdx = charArr[startIdx][1]
    endIdx = charArr[endIdx][2]
    return string.sub(content, startIdx, endIdx)
  end
}, class.Base)
