return {
  Demo = {
    {
      id = "JumpToLayer2",
      style = ComponentUIStyle.Jump,
      displayName = "\232\183\179\232\189\172",
      children = {
        {
          id = "open",
          children = {
            {id = "speed"}
          }
        },
        {id = "position"}
      }
    }
  },
  base1 = {
    {
      id = "param1",
      children = {
        {id = "param2"},
        {id = "param3"}
      },
      switchCloseShowChildren = {"param3"}
    }
  }
}
