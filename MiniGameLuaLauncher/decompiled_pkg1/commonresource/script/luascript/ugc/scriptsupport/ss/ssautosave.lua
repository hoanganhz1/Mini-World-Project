_G.SSClassAutoSave = {}
SSClassAutoSave.__index = SSClassAutoSave
SSClassAutoSave.delay_ticks = 10
SSClassAutoSave.cd_ticks = 1200
SSClassAutoSave.callback_save = nil
SSClassAutoSave.save_flag = nil
SSClassAutoSave.cur_save_tick = nil
SSClassAutoSave.cur_cd_tick = nil

function SSClassAutoSave:Instance(callback_save)
  if type(callback_save) ~= "function" then
    return nil
  end
  local ins = {}
  setmetatable(ins, self)
  self.callback_save = callback_save
  self:InitData()
  return ins
end

function SSClassAutoSave:InitData()
  self.save_flag = false
  self.cur_save_tick = 0
  self.cur_cd_tick = 0
end

function SSClassAutoSave:SetFlag()
  self.save_flag = true
end

function SSClassAutoSave:CleanFlag()
  self:InitData()
end

function SSClassAutoSave:Tick()
  if self.cur_cd_tick > 0 then
    self.cur_cd_tick = self.cur_cd_tick - 1
    return
  end
  if self.save_flag then
    self.cur_save_tick = self.cur_save_tick + 1
    if self.cur_save_tick >= SSClassAutoSave.delay_ticks then
      self:CleanFlag()
      self.cur_cd_tick = SSClassAutoSave.cd_ticks
      if self.callback_save then
        self.callback_save()
      end
    end
  end
end
