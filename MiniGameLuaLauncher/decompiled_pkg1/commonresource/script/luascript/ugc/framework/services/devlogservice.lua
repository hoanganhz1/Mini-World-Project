local DevLogService = {}

function DevLogService.ErrorLog(tag, error)
  MiniLog(tag, error)
end

return DevLogService
