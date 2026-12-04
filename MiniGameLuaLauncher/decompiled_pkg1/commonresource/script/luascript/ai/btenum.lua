if not BTClass then
  assert(false)
  return
end
local BTEnumClass = BTClass:Class("BTEnum")
BTEnumClass.BTNODERESULT = {
  SUCCESS = 0,
  FAIL = 1,
  WAIT = 2,
  LOGIC_WAIT = 3,
  NO_RUN = 4
}
