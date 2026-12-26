{ lib, pkgs }:
# Semantic Carbonfox palette loaded from the DMS custom theme JSON. Everything
# that cannot consume nightfox.nvim directly (GTK, KDE, Obsidian, omp, Vicinae,
# Steam) is rendered from this single palette instead of Stylix's base16 roles.
let
  theme = builtins.fromJSON (builtins.readFile ../DMS/themes/carbonfox/theme.json);
  inherit (theme) dark light;

  hexChars = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    "a" = 10;
    "b" = 11;
    "c" = 12;
    "d" = 13;
    "e" = 14;
    "f" = 15;
  };
  hexToInt = s: lib.foldl' (acc: c: acc * 16 + hexChars.${c}) 0 (lib.stringToCharacters s);
  rgb =
    hex:
    let
      h = lib.removePrefix "#" (lib.toLower hex);
      part = start: toString (hexToInt (builtins.substring start 2 h));
    in
    "${part 0},${part 2},${part 4}";

  # Nightfox carbonfox terminal palette (extra/carbonfox/kitty.conf).
  ansi16 = [
    "#282828"
    "#ee5396"
    "#25be6a"
    "#08bdba"
    "#78a9ff"
    "#be95ff"
    "#33b1ff"
    "#dfdfe0"
    "#484848"
    "#f16da6"
    "#46c880"
    "#2dc7c4"
    "#8cb6ff"
    "#c8a5ff"
    "#52bdff"
    "#e4e4e5"
  ];

  renderSections =
    sections:
    lib.concatStrings (
      map (
        s: "[${s.name}]\n" + lib.concatStrings (lib.mapAttrsToList (k: v: "${k}=${v}\n") s.attrs) + "\n"
      ) sections
    );

  kdeColorGroup =
    {
      bg,
      bgAlt,
      fg,
      fgInactive,
      fgActive,
      fgLink,
      fgVisited,
      fgNegative,
      fgNeutral,
      fgPositive,
    }:
    {
      BackgroundAlternate = rgb bgAlt;
      BackgroundNormal = rgb bg;
      DecorationFocus = rgb fgActive;
      DecorationHover = rgb fgActive;
      ForegroundActive = rgb fgActive;
      ForegroundInactive = rgb fgInactive;
      ForegroundLink = rgb fgLink;
      ForegroundNegative = rgb fgNegative;
      ForegroundNeutral = rgb fgNeutral;
      ForegroundNormal = rgb fg;
      ForegroundPositive = rgb fgPositive;
      ForegroundVisited = rgb fgVisited;
    };

  kdeNormalGroup =
    p: bg: bgAlt:
    kdeColorGroup {
      inherit bg bgAlt;
      fg = p.surfaceText;
      fgInactive = p.surfaceVariantText;
      fgActive = p.primary;
      fgLink = p.primary;
      fgVisited = p.tertiary;
      fgNegative = p.error;
      fgNeutral = p.warning;
      fgPositive = p.success;
    };

  # Selection uses the primary accent as its background, so every foreground in
  # that group is the on-primary colour instead of a low-contrast accent hue.
  kdeSelectionGroup =
    p:
    kdeColorGroup {
      bg = p.primary;
      bgAlt = p.primary;
      fg = p.primaryText;
      fgInactive = p.primaryText;
      fgActive = p.primaryText;
      fgLink = p.primaryText;
      fgVisited = p.primaryText;
      fgNegative = p.primaryText;
      fgNeutral = p.primaryText;
      fgPositive = p.primaryText;
    };

  kdeScheme =
    schemeName: displayName: p:
    renderSections [
      {
        name = "ColorEffects:Disabled";
        attrs = {
          Color = rgb p.surfaceVariantText;
          ColorAmount = "0";
          ColorEffect = "0";
          ContrastAmount = "0.65";
          ContrastEffect = "1";
          IntensityAmount = "0.1";
          IntensityEffect = "2";
        };
      }
      {
        name = "ColorEffects:Inactive";
        attrs = {
          ChangeSelectionColor = "true";
          Color = rgb p.outline;
          ColorAmount = "0.025";
          ColorEffect = "2";
          ContrastAmount = "0.1";
          ContrastEffect = "2";
          Enable = "false";
          IntensityAmount = "0";
          IntensityEffect = "0";
        };
      }
      {
        name = "Colors:Button";
        attrs = kdeNormalGroup p p.background p.surfaceContainerHigh;
      }
      {
        name = "Colors:Complementary";
        attrs = kdeNormalGroup p p.background p.surfaceContainerHigh;
      }
      {
        name = "Colors:Header";
        attrs = kdeNormalGroup p p.surfaceContainerLow p.surface;
      }
      {
        name = "Colors:Header][Inactive";
        attrs = kdeNormalGroup p p.surface p.surfaceContainerHigh;
      }
      {
        name = "Colors:Selection";
        attrs = kdeSelectionGroup p;
      }
      {
        name = "Colors:Tooltip";
        attrs = kdeNormalGroup p p.surfaceContainerLow p.surface;
      }
      {
        name = "Colors:View";
        attrs = kdeNormalGroup p p.background p.surface;
      }
      {
        name = "Colors:Window";
        attrs = kdeNormalGroup p p.surface p.surfaceContainerHigh;
      }
      {
        name = "General";
        attrs = {
          ColorScheme = schemeName;
          Name = displayName;
        };
      }
      {
        name = "KDE";
        attrs = {
          contrast = "4";
        };
      }
      {
        name = "WM";
        attrs = {
          activeBackground = rgb p.surfaceContainerHigh;
          activeBlend = rgb p.surfaceText;
          activeForeground = rgb p.surfaceText;
          inactiveBackground = rgb p.surface;
          inactiveBlend = rgb p.surfaceVariantText;
          inactiveForeground = rgb p.surfaceVariantText;
        };
      }
    ];

  gtkCss = p: ''
    /* Carbonfox semantic palette (Configs/DMS/themes/carbonfox/theme.json). */
    @define-color destructive_bg_color ${p.error};
    @define-color destructive_fg_color ${p.errorText};
    @define-color error_bg_color ${p.error};
    @define-color error_fg_color ${p.errorText};
    @define-color error_color ${p.error};
    @define-color warning_color ${p.warning};
    @define-color warning_bg_color ${p.warning};
    @define-color warning_fg_color ${p.warningText};
    @define-color success_color ${p.success};
    @define-color success_bg_color ${p.success};
    @define-color success_fg_color ${p.successText};
    @define-color accent_color ${p.primary};
    @define-color accent_fg_color ${p.primaryText};
    @define-color accent_bg_color ${p.primary};
    @define-color window_bg_color ${p.surfaceContainer};
    @define-color window_fg_color ${p.surfaceText};
    @define-color view_bg_color ${p.surfaceContainerLow};
    @define-color view_fg_color ${p.surfaceText};
    @define-color headerbar_bg_color ${p.surfaceContainerHigh};
    @define-color headerbar_fg_color ${p.surfaceText};
    @define-color sidebar_bg_color ${p.surfaceContainerHigh};
    @define-color sidebar_fg_color ${p.surfaceText};
    @define-color secondary_sidebar_bg_color ${p.surfaceContainer};
    @define-color secondary_sidebar_fg_color ${p.surfaceText};
    @define-color card_bg_color ${p.surfaceContainerHigh};
    @define-color card_fg_color ${p.surfaceText};
    @define-color overview_bg_color ${p.surfaceContainerHigh};
    @define-color overview_fg_color ${p.surfaceText};
    @define-color popover_bg_color ${p.surfaceContainerHigh};
    @define-color popover_fg_color ${p.surfaceText};
    @define-color dialog_bg_color ${p.surfaceContainer};
    @define-color dialog_fg_color ${p.surfaceText};

    @define-color headerbar_backdrop_color @window_bg_color;
    @define-color sidebar_backdrop_color @sidebar_bg_color;
    @define-color theme_unfocused_fg_color @window_fg_color;
    @define-color theme_unfocused_text_color @view_fg_color;
    @define-color theme_unfocused_bg_color @window_bg_color;
    @define-color theme_unfocused_base_color @window_bg_color;
    @define-color theme_unfocused_selected_bg_color @accent_bg_color;
    @define-color theme_unfocused_selected_fg_color @accent_fg_color;

    .navigation-sidebar row:selected,
    .navigation-sidebar child:selected,
    .navigation-sidebar flowboxchild:selected {
      background-color: ${p.secondaryContainer};
      color: ${p.onSecondaryContainer};
    }
  '';

  obsidianBlock = mode: p: ''
    body.theme-${mode} {
      color-scheme: ${mode};

      --color-base-00: ${p.background} !important;
      --color-base-05: ${p.surfaceContainerLowest} !important;
      --color-base-10: ${p.surfaceContainerLow} !important;
      --color-base-15: ${p.surfaceContainerLow} !important;
      --color-base-20: ${p.surfaceContainer} !important;
      --color-base-25: ${p.surfaceContainerHigh} !important;
      --color-base-30: ${p.surfaceContainerHighest} !important;
      --color-base-35: ${p.surfaceVariant} !important;
      --color-base-40: ${p.outlineVariant} !important;
      --color-base-50: ${p.outline} !important;
      --color-base-60: ${p.surfaceVariantText} !important;
      --color-base-70: ${p.surfaceVariantText} !important;
      --color-base-100: ${p.surfaceText} !important;

      --background-primary: ${p.background} !important;
      --background-primary-alt: ${p.surfaceContainerLow} !important;
      --background-secondary: ${p.surfaceContainer} !important;
      --background-secondary-alt: ${p.surfaceContainerLow} !important;
      --background-tertiary: ${p.surfaceContainerHigh} !important;
      --background-modifier-border: ${p.outlineVariant} !important;
      --background-modifier-border-hover: ${p.outline} !important;
      --background-modifier-border-focus: ${p.primary} !important;
      --background-modifier-form-field: ${p.surfaceContainerHigh} !important;
      --background-modifier-hover: ${p.surfaceContainerHigh} !important;
      --background-modifier-active-hover: ${p.surfaceContainerHighest} !important;
      --interactive-normal: ${p.surfaceContainerHigh} !important;
      --interactive-hover: ${p.surfaceContainerHighest} !important;

      --text-normal: ${p.surfaceText} !important;
      --text-muted: ${p.surfaceVariantText} !important;
      --text-faint: ${p.outline} !important;
      --text-on-accent: ${p.primaryText} !important;
      --text-accent: ${p.primary} !important;
      --text-accent-hover: color-mix(in srgb, ${p.primary} 75%, ${p.surfaceText}) !important;
      --text-selection: ${p.primary}4d !important;
      --caret-color: ${p.primary} !important;

      --interactive-accent: ${p.primary} !important;
      --interactive-accent-hover: color-mix(in srgb, ${p.primary} 85%, ${p.primaryText}) !important;
      --color-accent: ${p.primary} !important;
      --color-accent-1: ${p.primary} !important;
      --color-accent-2: color-mix(in srgb, ${p.primary} 85%, ${p.primaryText}) !important;
      --color-accent-3: ${p.primary} !important;

      --tab-text-color: ${p.surfaceVariantText} !important;
      --tab-text-color-active: ${p.surfaceText} !important;
      --tab-text-color-focused: ${p.surfaceVariantText} !important;
      --tab-text-color-focused-active: ${p.surfaceText} !important;
      --tab-text-color-focused-active-current: ${p.surfaceText} !important;
      --tab-background-active: ${p.background} !important;
      --tab-outline-color: ${p.outlineVariant} !important;
      --titlebar-text-color: ${p.surfaceVariantText} !important;
      --titlebar-text-color-focused: ${p.surfaceText} !important;
      --divider-color: ${p.outlineVariant} !important;

      --blockquote-border-color: ${p.primary} !important;
      --tag-background: ${p.primaryContainer} !important;
      --tag-background-hover: color-mix(in srgb, ${p.primaryContainer} 80%, ${p.primary}) !important;
      --tag-color: ${p.onPrimaryContainer} !important;
      --tag-border-color: ${p.outlineVariant} !important;
      --tag-border-color-hover: ${p.outline} !important;
      --text-highlight-bg: ${p.tertiaryContainer}99 !important;
      --text-highlight-bg-active: ${p.tertiary}66 !important;
      --checkbox-color: ${p.primary} !important;
      --checkbox-color-hover: color-mix(in srgb, ${p.primary} 85%, ${p.primaryText}) !important;
      --scrollbar-thumb-bg: ${p.outlineVariant}80 !important;
      --scrollbar-active-thumb-bg: ${p.outline} !important;
      --link-color: ${p.primary} !important;
      --link-color-hover: color-mix(in srgb, ${p.primary} 75%, ${p.surfaceText}) !important;
      --workspace-background-translucent: ${p.background}cc !important;
    }
  '';

  obsidianCss = ''
    /* Static Carbonfox palette generated from Configs/DMS/themes/carbonfox/theme.json.
       Installed as the "dms-matugen" snippet so existing vault appearance.json
       files keep it enabled without being rewritten. */
    ${obsidianBlock "dark" dark}

    ${obsidianBlock "light" light}
  '';

  ompTheme = name: p: {
    "$schema" =
      "https://raw.githubusercontent.com/can1357/oh-my-pi/main/packages/coding-agent/theme-schema.json";
    inherit name;
    colors = {
      accent = p.primary;
      border = p.outlineVariant;
      borderAccent = p.primary;
      borderMuted = p.surfaceVariant;
      success = p.success;
      error = p.error;
      warning = p.warning;
      muted = p.surfaceVariantText;
      dim = p.outline;
      text = p.surfaceText;
      assistantMessageText = p.surfaceText;
      thinkingText = p.surfaceVariantText;
      selectedBg = p.primaryContainer;
      userMessageBg = p.surfaceContainerLow;
      userMessageText = p.surfaceText;
      customMessageBg = p.surfaceContainer;
      customMessageText = p.surfaceText;
      customMessageLabel = p.tertiary;
      toolPendingBg = p.surfaceContainerLow;
      toolSuccessBg = p.surfaceContainerLow;
      toolErrorBg = p.errorContainer;
      toolTitle = p.surfaceText;
      toolOutput = p.surfaceVariantText;
      mdHeading = p.primary;
      mdLink = p.secondary;
      mdExtensionLink = p.tertiary;
      mdLinkUrl = p.outline;
      mdCode = p.tertiary;
      mdCodeBlock = p.surfaceText;
      mdCodeBlockBorder = p.outlineVariant;
      mdQuote = p.surfaceVariantText;
      mdQuoteBorder = p.outlineVariant;
      mdHr = p.outlineVariant;
      mdListBullet = p.primary;
      toolDiffAdded = p.success;
      toolDiffRemoved = p.error;
      toolDiffContext = p.outline;
      syntaxComment = p.surfaceVariantText;
      syntaxKeyword = p.tertiary;
      syntaxFunction = p.primary;
      syntaxVariable = p.surfaceText;
      syntaxString = p.success;
      syntaxNumber = p.secondary;
      syntaxType = p.warning;
      syntaxOperator = p.surfaceVariantText;
      syntaxPunctuation = p.outline;
      thinkingOff = p.outline;
      thinkingMinimal = p.outline;
      thinkingLow = p.primary;
      thinkingMedium = p.secondary;
      thinkingHigh = p.tertiary;
      thinkingXhigh = p.error;
      thinkingMax = p.error;
      bashMode = p.success;
      pythonMode = p.warning;
      statusLineBg = p.surfaceContainerLowest;
      statusLineSep = p.outlineVariant;
      statusLineModel = p.primary;
      statusLinePath = p.surfaceText;
      statusLineGitClean = p.success;
      statusLineGitDirty = p.warning;
      statusLineContext = p.surfaceVariantText;
      statusLineSpend = p.tertiary;
      statusLineStaged = p.success;
      statusLineDirty = p.warning;
      statusLineUntracked = p.outline;
      statusLineOutput = p.secondary;
      statusLineCost = p.tertiary;
      statusLineSubagents = p.primary;
      subagent1 = p.primary;
      subagent2 = p.secondary;
      subagent3 = p.tertiary;
      subagent4 = p.primaryFixedDim;
      subagent5 = p.tertiaryFixedDim;
      subagent6 = p.info;
    };
    export = {
      pageBg = p.background;
      cardBg = p.surfaceContainerLow;
      infoBg = p.surfaceContainer;
    };
    terminal = {
      background = p.background;
      foreground = p.surfaceText;
      chrome = p.surfaceContainerLowest;
      widget = p.surfaceContainerHigh;
      ansi = ansi16;
    };
  };

  vicinaeTheme = name: mode: p: {
    meta = {
      inherit name;
      description = "Carbonfox palette from nightfox.nvim";
      variant = mode;
      inherits = "vicinae-${mode}";
    };
    colors = {
      core = {
        accent = p.primary;
        accent_foreground = p.primaryText;
        background = p.background;
        foreground = p.surfaceText;
        secondary_background = p.surfaceContainer;
        border = p.outlineVariant;
      };
      main_window.border = p.outlineVariant;
      settings_window.border = p.outline;
      accents = {
        blue = p.primary;
        green = p.success;
        magenta = p.tertiary;
        orange = p.warning;
        red = p.error;
        yellow = p.warning;
        cyan = p.info;
        purple = p.tertiary;
      };
      text = {
        default = p.surfaceText;
        muted = p.surfaceVariantText;
        danger = p.error;
        success = p.success;
        placeholder = {
          name = p.surfaceVariantText;
          opacity = 0.6;
        };
        selection = {
          background = p.primary;
          foreground = p.primaryText;
        };
        links = {
          default = p.primary;
          visited = {
            name = p.tertiary;
            darker = 20;
          };
        };
      };
      input = {
        border = p.outline;
        border_focus = p.primary;
        border_error = p.error;
      };
      button.primary = {
        background = p.surfaceContainerHigh;
        foreground = p.surfaceText;
        hover.background = p.surfaceContainerHighest;
        focus.outline = p.primary;
      };
      list.item = {
        hover = {
          background = p.surfaceContainerHigh;
          foreground = p.surfaceText;
        };
        selection = {
          background = p.primaryContainer;
          foreground = p.onPrimaryContainer;
          secondary_background = p.primaryContainer;
          secondary_foreground = p.onPrimaryContainer;
        };
      };
      grid.item = {
        background = p.surfaceContainer;
        hover.outline = p.secondary;
        selection.outline = p.primary;
      };
      scrollbars.background = p.surfaceContainerHigh;
      tooltip = {
        background = p.surfaceContainerHigh;
        foreground = p.surfaceText;
        border = p.outlineVariant;
      };
      loading = {
        bar = p.primary;
        spinner = p.primary;
      };
    };
  };

  # Material token names expected by the Steam Decky CSS slot.
  materialTokens = p: {
    primary = p.primary;
    on_primary = p.primaryText;
    primary_container = p.primaryContainer;
    on_primary_container = p.onPrimaryContainer;
    primary_fixed = p.primaryFixed;
    primary_fixed_dim = p.primaryFixedDim;
    on_primary_fixed = p.onPrimaryFixed;
    on_primary_fixed_variant = p.onPrimaryFixedVariant;
    secondary = p.secondary;
    on_secondary = p.secondaryText;
    secondary_container = p.secondaryContainer;
    on_secondary_container = p.onSecondaryContainer;
    secondary_fixed = p.secondaryFixed;
    secondary_fixed_dim = p.secondaryFixedDim;
    on_secondary_fixed = p.onSecondaryFixed;
    on_secondary_fixed_variant = p.onSecondaryFixedVariant;
    tertiary = p.tertiary;
    on_tertiary = p.tertiaryText;
    tertiary_container = p.tertiaryContainer;
    on_tertiary_container = p.onTertiaryContainer;
    tertiary_fixed = p.tertiaryFixed;
    tertiary_fixed_dim = p.tertiaryFixedDim;
    on_tertiary_fixed = p.onTertiaryFixed;
    on_tertiary_fixed_variant = p.onTertiaryFixedVariant;
    error = p.error;
    on_error = p.errorText;
    error_container = p.errorContainer;
    on_error_container = p.onErrorContainer;
    background = p.background;
    on_background = p.backgroundText;
    outline = p.outline;
    outline_variant = p.outlineVariant;
    inverse_on_surface = p.inverseOnSurface;
    inverse_surface = p.inverseSurface;
    inverse_primary = p.inversePrimary;
    shadow = p.shadow;
    surface_tint = p.surfaceTint;
    scrim = p.scrim;
    surface = p.surface;
    on_surface = p.surfaceText;
    surface_variant = p.surfaceVariant;
    on_surface_variant = p.surfaceVariantText;
    surface_container_highest = p.surfaceContainerHighest;
    surface_container_high = p.surfaceContainerHigh;
    surface_container = p.surfaceContainer;
    surface_container_low = p.surfaceContainerLow;
    surface_container_lowest = p.surfaceContainerLowest;
    surface_dim = p.surfaceDim;
    surface_bright = p.surfaceBright;
  };

  steamVars =
    suffix: p:
    lib.concatStrings (
      lib.mapAttrsToList (token: value: "    --md-sys-color-${token}-${suffix}: ${value};\n") (
        materialTokens p
      )
    );

  steamCss = ''
    /* Carbonfox palette for the "Material You" Decky/CSSLoader theme custom slot.
       Installed on the Steam Deck host; based on Configs/DMS/themes/carbonfox/theme.json. */
    :root {
    ${steamVars "light" light}
    ${steamVars "dark" dark}
    }
  '';
in
{
  inherit
    theme
    dark
    light
    ansi16
    kdeScheme
    gtkCss
    obsidianCss
    ompTheme
    vicinaeTheme
    steamCss
    ;
}
