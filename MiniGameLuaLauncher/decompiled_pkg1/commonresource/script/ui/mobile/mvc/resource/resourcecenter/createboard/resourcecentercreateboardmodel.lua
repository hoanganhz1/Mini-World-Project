local ResourceCenterCreateBoardModel = Class("ResourceCenterCreateBoardModel", ClassList.UIBaseModel)

function ResourceCenterCreateBoardModel:Create(param)
  return ClassList.ResourceCenterCreateBoardModel.new(param)
end

function ResourceCenterCreateBoardModel:Init()
end

function ResourceCenterCreateBoardModel:ReloadResources(ret)
  if ret and ret.code == 0 then
    self.define.current_show_resources = ret.data
  else
    print("ResourceCenterCreateBoardModel:ReloadResources( ret ):", ret)
  end
end
