local UgcBluePrintUIHelper = ClassEx("UgcBluePrintUIHelper")
local instance

function UgcBluePrintUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.UgcBluePrintUIHelper.instance()
  end
  return instance
end

function UgcBluePrintUIHelper:Init()
  self.openBluePrintList = nil
end

function UgcBluePrintUIHelper:SetOpenBluePrintCB(call_back)
  self.openBluePrintList = call_back
end

function UgcBluePrintUIHelper:OnResourceMainCloseClick()
  if self.openBluePrintList then
    self.openBluePrintList()
  end
end

function UgcBluePrintUIHelper:IsBluePrintCallBack()
  return self.openBluePrintList
end
