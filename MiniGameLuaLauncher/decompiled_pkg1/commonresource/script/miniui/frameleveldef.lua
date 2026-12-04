local FrameLevelDef = {}
FrameLevelDef = {
  PARENT = {Strata = FS_PARENT},
  BACKGROUND = {
    Strata = FS_BACKGROUND,
    DevNode = 1,
    SceneEditorSelectObj = 4,
    UgcVisualCode = 5
  },
  LOW = {Strata = FS_LOW},
  MEDIUM = {Strata = FS_MEDIUM},
  HIGH = {
    Strata = FS_HIGH,
    uiEditorNode = 20,
    AIEditorNode = 20,
    SceneTreeNode = 20,
    ugcTipsMask = 30,
    ugcConfirmTip = 40,
    ugcImport = 60,
    ugcChangeName = 70
  },
  DIALOG = {Strata = FS_DIALOG},
  FULLSCREEN = {Strata = FS_FULLSCREEN},
  FULLSCREEN_DIALOG = {Strata = FS_FULLSCREEN_DIALOG},
  TOOLTIP = {Strata = FS_TOOLTIP}
}
_G.FrameLevelDef = FrameLevelDef
