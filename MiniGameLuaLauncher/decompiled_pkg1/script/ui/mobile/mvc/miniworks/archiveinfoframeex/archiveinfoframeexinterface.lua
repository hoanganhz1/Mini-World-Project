function ArchiveInfoFrameExFrame_StandReportSingleEvent(cID, oID, event, eventTb)
  local sID = "48"
  
  if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
    return GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):StandReport(sID, cID, oID, event, eventTb)
  else
    standReportEvent(sID, cID, oID, event, eventTb)
  end
end
