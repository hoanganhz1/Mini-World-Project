local TaskTrackModel = Class("TaskTrackModel")

function TaskTrackModel:onLoad()
end

function TaskTrackModel:init()
  self.taskid = 0
  self.objectiveid = 0
end

function TaskTrackModel:setObjectiveId(id)
  self.objectiveid = id
end

function TaskTrackModel:getObjectiveId()
  return self.objectiveid
end

function TaskTrackModel:setTrackId(id)
  self.taskid = id
end

function TaskTrackModel:getTrackId()
  return self.taskid
end
