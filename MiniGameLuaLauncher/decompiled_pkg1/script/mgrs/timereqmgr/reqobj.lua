local reqObj = Class("reqObj")

function reqObj:Init(param)
  self.mKey = param.key
  self.mCallback = param.callback
  self.mCallParame = param.callParam
  self.mCallTime = param.callTime
  self.mDT = 0
end

function reqObj:update(dt)
  self.mDT = self.mDT + dt
  if self.mDT >= self.mCallTime then
    self.mCallback(self.mCallParame)
    self.mDT = 0
  end
end
