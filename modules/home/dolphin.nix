# Explorer settings from Windows: details view, hidden files, extensions, checkboxes
{
  programs.plasma.configFile.dolphinrc.General = {
    GlobalViewProps = true;          # same view in every folder (like "apply to all folders")
    ShowSelectionToggle = true;      # checkbox on hover ("item check boxes")
    RememberOpenedTabs = false;      # start fresh like Explorer
  };
  programs.plasma.configFile.dolphinrc.DetailsMode.PreviewSize = 22;   # compact details rows

  # global view: details list + hidden files ("Hidden items" on); extensions are always shown
  programs.plasma.dataFile."dolphin/view_properties/global/.directory".Dolphin = {
    ViewMode = 1;                    # 0 icons, 1 details, 2 compact
    HiddenFilesShown = true;
    Version = 4;
  };
}
