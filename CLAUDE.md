# LazyGoldClassic

Addon **World of Warcraft Classic** (Vanilla Era / Season of Discovery + TBC Classic) : boîte à
outils « gold-making ». Suit les profits d'artisanat, essence/element flips, farming (gathering),
et rendus de réputation, à partir des prix fournis par **Auctionator** (dépendance optionnelle).

Auteur : Sosh. SavedVariables : `LazyGoldDB`.

## Multi-version (.toc)
Deux fichiers `.toc`, WoW choisit selon le client :
- `LazyGoldClassic.toc` — Interface **20505** (TBC). Charge les fichiers **`*` non suffixés**
  (`UI/CreateUI.lua`, `UI/Frame.lua`, `Data/Essences.lua`…).
- `LazyGoldClassic_Vanilla.toc` — Interface **11508** (Era/SoD). Charge les variantes
  **`*_classic.lua`** (`UI/CreateUI_classic.lua`, `UI/Frame_classic.lua`, `Data/Essences_classic.lua`…).

⚠️ Une modif d'UI/données doit souvent être répercutée dans **les deux** variantes (base + `_classic`).
Le code partagé (`Core/`, `Calculations/`, `Utils/`, `Data/` communs) est chargé par les deux tocs.

Détection du client dans `Core/Core.lua` : `LG.CLIENT` = `"TBC"` ou `"VANILLA"` (SoD = branche VANILLA).

## Architecture
- `Core/Core.lua` — table globale `LazyGold` (alias `LG`), init DB, `LG.TABS`, `LG:InitAddon`.
- `Core/Update.lua` — `LG:SetTab`, `LG:Update` (rebuild des lignes selon l'onglet courant).
- `Core/Events.lua` — events (AH scan Auctionator, TRADE_SKILL_SHOW → cache recettes connues).
- `Data/` — tables statiques (recettes, prix vendeurs, essences, réputations…).
- `Calculations/` — une vue par onglet (EssenceFlip, GatheringProfit, ProfessionView, WarEffort…).
- `UI/` — frames, dropdown de sélection de vue, boutons, panneau de réglages.
- `libs/` — LibStub, LibDataBroker-1.1, LibDBIcon-1.0 (icône minimap). **Ne pas éditer.**

## Piège API majeur : taint des menus déroulants
**Ne JAMAIS utiliser l'API partagée `UIDropDownMenu*` de Blizzard** (`UIDropDownMenuTemplate`,
`UIDropDownMenu_Initialize`, `UIDropDownMenu_AddButton`, `CloseDropDownMenus`, `ToggleDropDownMenu`).
Elle écrit dans des globales partagées (`UIDROPDOWNMENU_OPEN_MENU`…) → **taint** qui déborde sur du
code protégé de Blizzard. Symptôme réel corrigé : `ADDON_ACTION_BLOCKED … 'Search()'` dans le
Group Finder Vanilla dès qu'on lançait une recherche de groupe.

✅ Utiliser l'**API `Menu` moderne** (taint-safe), dispo en Era/TBC via `Blizzard_Menu` :
```lua
local dd = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
dd:SetWidth(180)
dd:SetupMenu(function(dropdown, rootDescription)
    rootDescription:CreateTitle("-- Section --")
    rootDescription:CreateRadio("Label",
        function(value) return LG.currentTab == value end,   -- IsSelected(data)
        function(value) LG:SetTab(value) end,                -- SetSelected(data)
        someValue)                                           -- data
end)
dd:GenerateMenu()   -- rafraîchit le texte affiché quand la sélection change hors-menu
```
Le texte du bouton reflète automatiquement le radio sélectionné. Pas de `CloseDropDownMenus()` :
les menus modernes se ferment seuls.

Réglages : `Settings.CreateDropdown` (API Blizzard Settings) est OK — ce n'est pas le système taintant.

## Slash / accès
`/lg` ouvre/ferme la fenêtre. Icône minimap (clic gauche : ouvrir/fermer).

## Validation
Pas de build. Valider la syntaxe Lua (idéalement 5.1). Tester in-game : `/reload`, ouvrir `/lg`,
changer d'onglet via le dropdown, puis **ouvrir le Group Finder et lancer une recherche** pour
confirmer l'absence de `ADDON_ACTION_BLOCKED`.
