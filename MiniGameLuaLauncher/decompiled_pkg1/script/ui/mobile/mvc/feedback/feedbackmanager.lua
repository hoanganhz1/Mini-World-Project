local FeedbackManager = Class("FeedbackManager")
local instance

function FeedbackManager:GetInst()
  if instance == nil then
    instance = ClassList.FeedbackManager.instance()
  end
  return instance
end

function FeedbackManager:Init()
  self.data = {}
  self.define = {}
  self.define.feedBackList = {
    {
      type = 1,
      name = GetS(35801)
    },
    {
      type = 2,
      name = GetS(35802)
    },
    {
      type = 3,
      name = GetS(35803)
    },
    {
      type = 4,
      name = GetS(35804)
    },
    {
      type = 5,
      name = GetS(35805)
    },
    {
      type = 6,
      name = GetS(35806)
    },
    {
      type = 7,
      name = GetS(35807)
    },
    {
      type = 8,
      name = GetS(35808),
      content = GetS(35812)
    },
    {
      type = 9,
      name = GetS(35809),
      content = GetS(35811)
    },
    {
      type = 10,
      name = GetS(3027)
    }
  }
end

function FeedbackManager:GetFeedBackList()
  return self.define.feedBackList or {}
end
