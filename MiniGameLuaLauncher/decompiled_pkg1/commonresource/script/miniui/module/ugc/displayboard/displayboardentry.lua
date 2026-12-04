function OpenDisplayBoardPropertyView(mapid, uuid)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    
    "miniui/miniworld/common_comp",
    "miniui/miniworld/UIEditor"
  })
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("MiniUIManager"):OpenUI("DisplayBoardMain", "miniui/miniworld/ugc_displayboard", "DisplayBoardMainAutoGen", {
      [1] = mapid,
      [2] = uuid,
      disableOperateUI = true
    })
  else
    GetInst("MiniUIManager"):OpenUI("DisplayBoardMain", "miniui/miniworld/ugc_displayboard", "DisplayBoardMainAutoGen", {
      mapid,
      uuid,
      disableOperateUI = true
    })
  end
  local displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not displayBoardMainAutoGen or not displayBoardMainAutoGen.ctrl then
    return
  end
  if displayBoardMainAutoGen.ctrl.RefreshDisplayBoard then
    displayBoardMainAutoGen.ctrl:RefreshDisplayBoard()
    displayBoardMainAutoGen.ctrl:SetSelectViewVisible(true)
  end
end

function OnSelctDisplayboardChanged(mapid, uuid)
  if UGCModeMgr and not UGCModeMgr:IsEditing() then
    return
  end
  if uuid <= 0 then
    return
  end
  local displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not displayBoardMainAutoGen or not displayBoardMainAutoGen.ctrl then
    return
  end
  displayBoardMainAutoGen:init({
    [1] = mapid,
    [2] = uuid,
    disableOperateUI = true
  })
  if displayBoardMainAutoGen.ctrl.RefreshDisplayBoard then
    displayBoardMainAutoGen.ctrl:RefreshDisplayBoard()
  end
end

function RefreshDisplayBoard(mapid, uuid)
  if UGCModeMgr and not UGCModeMgr:IsEditing() then
    return
  end
  local displayBoardMainAutoGen = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not displayBoardMainAutoGen or not displayBoardMainAutoGen.ctrl then
    return
  end
  if displayBoardMainAutoGen.ctrl.RefreshDisplayBoard then
    displayBoardMainAutoGen.ctrl:RefreshDisplayBoard()
  end
end

function DisplayBoard_IsVideoLinkEnable(curVideoLink)
  if not curVideoLink then
    return false
  end
  if isAbroadEvn() then
    if string.find(curVideoLink, "mdownload.miniworldgame.com") or string.find(curVideoLink, "minioss.miniaixue.com") then
      return true
    end
  elseif string.find(curVideoLink, "mdownload.mini1.cn") or string.find(curVideoLink, "minioss.miniaixue.com") then
    return true
  end
  if not (ns_version and ns_version.video_trigger_URL) or not ns_version.video_trigger_URL.url then
    return false
  end
  local videoLinkTable = StringSplit(ns_version.video_trigger_URL.url, ",") or {}
  for _, link in ipairs(videoLinkTable) do
    if link == curVideoLink then
      return true
    end
  end
  return false
end

function DisplayBoard_GetVideoBoardMaxNum()
  return 3
end

function OnDisplayBoardReachLimit(videoBoardNum)
  ShowGameTipsWithoutFilter(GetS(14549, videoBoardNum), 3)
end
