local UIStageLoading = SandboxClass:Class("UIStageLoading")

function UIStageLoading:constructor()
end

function UIStageLoading:destructor()
end

function UIStageLoading:ShowStageLoading(loadingStyle)
  if loadingStyle == UILoadingStyle.UI_LOADING_STYLE_NO then
    return
  end
end

function UIStageLoading:UpdateStageLoading(progress, loadingStyle)
  if loadingStyle == UILoadingStyle.UI_LOADING_STYLE_NO then
    return
  end
end

function UIStageLoading:HideStageLoading(loadingStyle)
  if loadingStyle == UILoadingStyle.UI_LOADING_STYLE_NO then
    return
  end
end

_G.UIStageLoading = UIStageLoading:new()
