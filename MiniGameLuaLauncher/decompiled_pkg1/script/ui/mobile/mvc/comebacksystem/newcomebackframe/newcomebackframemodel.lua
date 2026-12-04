local NewComeBackFrameModel = Class("NewComeBackFrameModel", ClassList.UIBaseModel)

function NewComeBackFrameModel:Create(param)
  return ClassList.NewComeBackFrameModel.new(param)
end

function NewComeBackFrameModel:Init()
  self.data = {}
  self.data.thread_timer_id = {
    0,
    0,
    0
  }
  self.data.download_times = {
    0,
    0,
    0
  }
end

function NewComeBackFrameModel:SetThreadDelayID(index, gid)
  self.data.thread_timer_id[index] = gid
end

function NewComeBackFrameModel:GetThreadDelayID(index)
  return self.data.thread_timer_id[index]
end

function NewComeBackFrameModel:SetDownloadTime(index, time)
  self.data.download_times[index] = time
end

function NewComeBackFrameModel:GetDownloadTime(index)
  return self.data.download_times[index]
end

function NewComeBackFrameModel:SetMaps(maps)
  self.data.maps = maps
end

function NewComeBackFrameModel:GetMaps()
  return self.data.maps
end
