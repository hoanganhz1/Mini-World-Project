if not class then
  return
end
return class.define("ApiMiniCode", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getSimilarityUgcVC = function(self, areaid, pos3, AreaSimilarityEnum)
    return self.Mini.minicode.getSimilarityUgcVC(areaid, pos3, AreaSimilarityEnum)
  end,
  getAreaBlockNumInfo = function(self, areaid, nBlockIdForNum)
    return self.Mini.minicode.getAreaBlockNumInfo(areaid, nBlockIdForNum)
  end
}, class.Base)
