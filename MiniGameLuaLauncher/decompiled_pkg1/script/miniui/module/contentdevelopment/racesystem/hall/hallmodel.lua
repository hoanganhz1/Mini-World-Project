local hallModel = Class("hallModel", ClassList.UIBaseModel)

function hallModel:Create(param)
  return ClassList.hallModel.new(param)
end

function hallModel:Init(param)
  self.super:Init(param)
  self.perfe = {}
  self.comend = {}
  self.Event = {}
  self.works = {}
  self.recommemd = {}
  self.personal = {}
end

function hallModel:DealParam(param)
  self.bannel = {}
  self.comend = {}
  for k, v in pairs(param) do
    if v then
      if 1 == v.type then
        table.insert(self.Event, v)
      elseif 2 == v.type then
        table.insert(self.comend, v)
      elseif 3 == v.type then
        table.insert(self.works, v)
      elseif 4 == v.type then
        self.recommemd = v
      end
    end
  end
end

function hallModel:DealPersonalParam(param)
end
