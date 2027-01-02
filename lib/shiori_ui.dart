/// Shiori (栞) UI component library for `umbrae-lab/shiori`.
///
/// Import this entry point in a themed Flutter app. See the offline example
/// for bookmark editing, feedback, artwork export and a media-free player.
///
/// - **Theme & Palettes**: [BotanicalPalette], [NouveauColors], [NouveauOklch],
///   [NouveauDualTokenScale], [NouveauTokenSlot], [NouveauDualTokenSwatch],
///   [NouveauDualTokenEditor], [NouveauPalette], [NouveauMotion],
///   [NouveauThemeExtension], [NouveauContextX], [NouveauTypography],
///   [buildNouveauTheme], [buildNouveauThemeFromSeeds],
///   [buildNouveauThemeFromPalette]
/// - **Metrics and surfaces**: [NouveauMetrics], [NouveauControlSize],
///   [NouveauMetricsContext], [NouveauPage], [NouveauAppBar], [NouveauCard],
///   [NouveauDivider], [nouveauSystemBars], [nouveauPageTransitions]
/// - **Actions**: [NouveauButton], [NouveauButtonVariant], [NouveauIconButton],
///   [NouveauTooltip], [NouveauBadge], [NouveauMenu], [NouveauMenuItem],
///   [NouveauActionButtons], [NouveauHeadingBar]
/// - **Forms and rows**: [NouveauTextField], [NouveauFieldStyle],
///   [NouveauFormMessage], [NouveauSelectableText], [NouveauSelectionArea],
///   [NouveauTextRole],
///   [NouveauDropdown], [NouveauChip], [NouveauListTile], [NouveauSwitch],
///   [NouveauSwitchTile], [NouveauCheckboxTile], [NouveauExpansionTile],
///   [NouveauSlider], [NouveauProgressBar], [NouveauSpinner]
/// - **Ornaments**: [NouveauWaveDivider], [NouveauArchFrame], [NouveauVineCard],
///   [NouveauVineButton], [ShioriCrest], [ShioriCrestPainter], [NouveauBotanicalOrb],
///   [ShioriWordmark], [NouveauSprig]
/// - **Brand**: [ShioriBookmark], [ShioriLaunchScreen],
///   [NouveauAniListIcon], [NouveauAniListBadge], [NouveauBrandIcon], [NouveauBrandPair]
/// - **Prism Primitives**: [PrismPress], [PrismGlassSurface], [PrismGlassDock],
///   [NouveauGlassCircleButton], [PillOption], [PrismSegmentedPill],
///   [PrismGlyphBadge], [PrismSectionHeader], [NouveauNoticeBanner], [PrismGroupedCard], [PrismListRow],
///   [PlayingWaveBars], [NouveauDragScroll], [NouveauNetworkImage], [NouveauStreamingShimmer],
///   [NouveauSkeletonLine], [NouveauImageReveal], [NouveauEmptyImageFrame], [NouveauBotanicalPlaceholder],
///   [NouveauSensitiveMask]
/// - **Refresh**: [NouveauRefreshIndicator], [NouveauRefreshIndicatorState]
/// - **Empty lists**: Use [NouveauCrestEmptyState.sliver] or
///   [NouveauSliverRemainingSpace] after the header. Pass
///   [NouveauAdaptiveShell.bottomInsetOf] as the reserved bottom space.
///   Use [NouveauAdaptiveShell.scrollPaddingOf] for lists without end padding.
/// - **Reordering**: [NouveauReorderableList], [NouveauReorderableRow]
/// - **Pills**: [NouveauTokenPill], [NouveauFactTone], [NouveauFactPill],
///   [NouveauSectionLinkPill], [NouveauSelectablePill], [NouveauDayPillItem],
///   [NouveauDayPillStrip]
/// - **Navigation & Search**: [NouveauAdaptiveShell], [NouveauSwipePager],
///   [NouveauPagerController], [NouveauTabs], [NouveauScrollStrip], [NouveauLicensePage],
///   [NouveauTabStyle], [NouveauSelectPill], [NouveauOptionPicker],
///   [NouveauSearchBar],
///   [NouveauSearchHint],
///   [NouveauSceneChooser], [NouveauSceneHeader], [NouveauSceneMatchCard],
///   [NouveauSceneMatchSkeleton], [showNouveauSceneComparison],
///   [NouveauCapsuleIconButton], [NouveauFilterCapsuleButton],
///   [NouveauGoldSpinActionButton], [NouveauFilterOption],
///   [NouveauFilterGroupData], [NouveauLabeledFilterRow], [NouveauFilterPanel]
/// - **Cards & Timeline**: [NouveauPosterLayout], [NouveauPosterCard], [AnimePosterCard],
///   [NouveauAudioDualBadge], [ResumeBackdropCard], [NouveauResumeCard],
///   [NouveauHistoryCard],
///   [NouveauReleaseNotes],
///   [NouveauDownloadStatus], [NouveauDownloadPanel], [NouveauDownloadTile],
///   [NouveauDownloadCard], [NouveauDownloadRow], [PrismGroupedSliverList],
///   [NouveauHeroSlide], [NouveauHeroSpotlightCarousel], [RankMedallion],
///   [NouveauPosterSlide], [NouveauPosterSpotlight],
///   [NouveauCatalogTile], [NouveauYearBadge], [NouveauCollectionCard],
///   [NouveauMetadataLine], [NouveauFilterDivider],
///   [NouveauIdentityDetails], [NouveauEpisodeRow], [NouveauEpisodeSwitcher],
///   [NouveauPosterThumbnail], [NouveauPosterResult],
///   [NouveauRankingRowCard], [NouveauVineTimelineRow]
/// - **Sharing**: [NouveauShareContent], [NouveauSharePreview],
///   [NouveauShareAction], [NouveauSharePanel], [NouveauShareCard],
///   [NouveauMatrixCode], [NouveauShareDialog]
/// - **Discussion**: [NouveauPostAuthor], [NouveauPostCard],
///   [NouveauPostReply], [NouveauPostTypography], [NouveauPostAction],
///   [NouveauPostActions]
/// - **Community**: [NouveauContentPanel], [NouveauFavoriteButton],
///   [NouveauCodeBlock], [NouveauQuoteBlock], [NouveauReplyBranch], [NouveauImageConsent]
/// - **Threads**: [NouveauThreadFeed], [NouveauThreadSummary], [NouveauThreadToolbar]
/// - **Articles**: [NouveauArticle], [NouveauArticleBlock], [NouveauTextMark]
/// - **Profiles**: [NouveauAvatar], [NouveauIdentityCard], [NouveauProfileHeader],
///   [NouveauFactGrid], [NouveauColorSwatch], [nouveauContrastingInk]
/// - **Credits**: [NouveauCredit], [NouveauCreditCard], [NouveauCastRail], [NouveauCastTile]
/// - **Statistics & Taste**: [NouveauActivityCalendar], [NouveauDistributionRow],
///   [NouveauStatusLegend], [NouveauStatusSegment],
///   [NouveauScoreBucket], [NouveauScoreHistogram],
///   [NouveauVitalityTone], [NouveauCompositionSlice],
///   [NouveauCompositionMeter], [NouveauCompositionRing],
///   [NouveauMascotMood], [NouveauBookmarkMascot],
///   [NouveauVitalityRow],
///   [NouveauTasteOverrideState], [NouveauTasteTileData],
///   [NouveauTasteMap], [NouveauTasteTagChip],
///   [NouveauTasteStrip], [NouveauTastePersonaCard],
///   [NouveauTasteSeedOption], [NouveauTasteGuideBanner],
///   [NouveauTasteFacetSummary], [NouveauTasteShareCard]
/// - **Search and identity**: [NouveauActiveFilter], [ShioriWordmarkButton]
/// - **Detail**: [NouveauDetailHeroHeader], [NouveauStarRating],
///   [NouveauDetailMetricsBar], [NouveauDetailActionBar], [NouveauSeasonItem],
///   [NouveauSeasonStrip], [NouveauRelationTimelineNode],
///   [NouveauRelationTimeline], [NouveauExpandableText], [NouveauEpisodeItem],
///   [NouveauEpisodeCard], [NouveauEpisodeStrip], [showNouveauEpisodeSheet],
///   [NouveauRecommendationRow], [NouveauFactHighlights],
///   [NouveauEpisodePillGrid]
/// - **Choices & Dialogs**: [NouveauChoiceCard], [NouveauDialog],
///   [showNouveauDialog], [showNouveauConfirmation], [showNouveauMessage]
/// - **Overlays & States**: [NouveauGlassBottomSheet], [showNouveauModalSheet],
///   [NouveauSheetSurface],
///   [NouveauInlineImage], [NouveauInlineEmote], [NouveauImageGallery],
///   [showNouveauImageGallery],
///   [NouveauToast], [NouveauToastTone], [NouveauToastPosition],
///   [NouveauToastAction], [showNouveauToast], [dismissNouveauToast],
///   [showNouveauGlassBottomSheet], [NouveauEditorSurface],
///   [NouveauPillFieldSurface], [NouveauSelectOption],
///   [NouveauSelectOptionTile], [showNouveauSelectOptionSheet],
///   [NouveauCrestEmptyState], [NouveauHomeSkeleton],
///   [NouveauSpotlightSkeleton], [NouveauPosterSkeleton], [NouveauParagraphSkeleton],
///   [NouveauEpisodeGridSkeleton], [NouveauPosterGridSkeleton], [NouveauTimelineSkeleton]
/// - **Theater Chrome**: [NouveauTheaterWorkbench], [NouveauTheaterConsoleCard],
///   [NouveauTheaterConsoleRow], [NouveauTheaterRoutePill],
///   [NouveauTheaterPrimaryPill], [NouveauCinemaTopBar],
///   [NouveauCaptionStyle], [NouveauCaptionSize], [NouveauCinemaCaption],
///   [NouveauCinemaSkipButton], [NouveauCinemaSpeedPopupButton],
///   [NouveauCinemaSubtitleTrack], [NouveauCinemaSubtitlePopupButton],
///   [NouveauCinemaNextButton], [NouveauCinemaSpinner],
///   [NouveauCinemaLoadingOverlay], [NouveauCinemaRetryPill],
///   [NouveauCinemaEpisodesButton], [NouveauCinemaMoreButton],
///   [NouveauCinemaGestureHud], [NouveauCinemaSeekHud],
///   [NouveauCinemaSeekBar],
///   [NouveauCinemaInfoOverlay],
///   [NouveauCinemaLayout], [NouveauCinemaControlsStyle], [NouveauCinemaBars],
///   [NouveauCinemaTransport], [NouveauCinemaIconButton],
///   [NouveauCinemaPlayPauseButton], [NouveauCinemaPositionIndicator],
///   [NouveauCinemaFullscreenButton],
///   [NouveauCinemaVolumeControl], [NouveauCinemaSideRail], [NouveauCinemaDimmer],
///   [NouveauCinemaNotice], [NouveauCinemaPlaybackFeedback],
///   [NouveauCinemaActionButton], [NouveauCinemaStatusCard],
///   [NouveauTheaterConsole], [NouveauTheaterPanelHeader],
///   [NouveauTheaterSourceRow], [NouveauTheaterSourcePicker],
///   [NouveauTheaterSourceItem], [NouveauTheaterAudioMenu],
///   [NouveauTheaterDesktopBar]
/// - **Cinema panels and editors**: [showNouveauCinemaPanel],
///   [NouveauCinemaPanelHeader], [NouveauCinemaEpisodeList],
///   [NouveauCinemaSettingsPanel], [NouveauCinemaSetting], [NouveauCinemaChoices],
///   [NouveauCinemaDivider], [NouveauCinemaStepper], [NouveauCinemaNumberDialog],
///   [NouveauCinemaInputSettings], [NouveauCinemaInputRow],
///   [NouveauCinemaShortcutEditor], [NouveauCinemaCaptionEditor],
///   [NouveauCinemaFrame], [NouveauCinemaFrameDialog]
library;

export 'src/cards/nouveau_activity_calendar.dart';
export 'src/cards/nouveau_article.dart';
export 'src/cards/nouveau_cast.dart';
export 'src/cards/nouveau_catalog_tile.dart';
export 'src/cards/nouveau_collection_card.dart';
export 'src/cards/nouveau_distribution.dart';
export 'src/cards/nouveau_download_library.dart';
export 'src/cards/nouveau_download_picker.dart';
export 'src/cards/nouveau_hero_carousel.dart';
export 'src/cards/nouveau_history_card.dart';
export 'src/cards/nouveau_identity_details.dart';
export 'src/cards/nouveau_post_card.dart';
export 'src/cards/nouveau_post_text.dart';
export 'src/cards/nouveau_poster_card.dart';
export 'src/cards/nouveau_poster_spotlight.dart';
export 'src/cards/nouveau_poster_thumbnail.dart';
export 'src/cards/nouveau_profile.dart';
export 'src/cards/nouveau_ranking_card.dart';
export 'src/cards/nouveau_release_notes.dart';
export 'src/cards/nouveau_share_card.dart';
export 'src/cards/nouveau_share_dialog.dart';
export 'src/cards/nouveau_share_panel.dart';
export 'src/cards/nouveau_taste_portrait.dart';
export 'src/cards/nouveau_thread_feed.dart';
export 'src/cards/nouveau_vine_timeline.dart';
export 'src/cards/resume_backdrop_card.dart';
export 'src/detail/nouveau_detail_hero_header.dart';
export 'src/detail/nouveau_detail_metrics.dart';
export 'src/detail/nouveau_episode_cards.dart';
export 'src/detail/nouveau_episode_pill_grid.dart';
export 'src/detail/nouveau_episode_row.dart';
export 'src/detail/nouveau_expandable_text.dart';
export 'src/detail/nouveau_fact_highlights.dart';
export 'src/detail/nouveau_recommendation_row.dart';
export 'src/detail/nouveau_relation_timeline.dart';
export 'src/detail/nouveau_season_strip.dart';
export 'src/navigation/nouveau_actions.dart';
export 'src/navigation/nouveau_adaptive_shell.dart';
export 'src/navigation/nouveau_heading_bar.dart';
export 'src/navigation/nouveau_license_page.dart';
export 'src/navigation/nouveau_option_picker.dart';
export 'src/navigation/nouveau_page.dart';
export 'src/navigation/nouveau_swipe_pager.dart';
export 'src/navigation/nouveau_tabs.dart';
export 'src/navigation/shiori_wordmark_button.dart';
export 'src/overlays/nouveau_dialog.dart';
export 'src/overlays/nouveau_image_gallery.dart';
export 'src/overlays/nouveau_sheets.dart';
export 'src/overlays/nouveau_states.dart';
export 'src/overlays/nouveau_toast.dart';
export 'src/overlays/shiori_launch_screen.dart';
export 'src/primitives/nouveau_avatar.dart';
export 'src/primitives/nouveau_brand_icon.dart';
export 'src/primitives/nouveau_button.dart';
export 'src/primitives/nouveau_chip.dart';
export 'src/primitives/nouveau_choice_card.dart';
export 'src/primitives/nouveau_content_blocks.dart';
export 'src/primitives/nouveau_drag_scroll.dart';
export 'src/primitives/nouveau_feedback_controls.dart';
export 'src/primitives/nouveau_fields.dart';
export 'src/primitives/nouveau_inline_image.dart';
export 'src/primitives/nouveau_network_image.dart';
export 'src/primitives/nouveau_pills.dart';
export 'src/primitives/nouveau_progress.dart';
export 'src/primitives/nouveau_refresh_indicator.dart';
export 'src/primitives/nouveau_reorderable_list.dart';
export 'src/primitives/nouveau_rows.dart';
export 'src/primitives/nouveau_sensitive_mask.dart';
export 'src/primitives/nouveau_text.dart';
export 'src/primitives/prism_glass_bar.dart';
export 'src/primitives/prism_grouped_sliver.dart';
export 'src/primitives/prism_kits.dart';
export 'src/primitives/prism_press.dart';
export 'src/primitives/prism_segmented_pill.dart';
export 'src/search/nouveau_active_filter.dart';
export 'src/search/nouveau_filter_panel.dart';
export 'src/search/nouveau_scene_search.dart';
export 'src/search/nouveau_search_bar.dart';
export 'src/search/nouveau_search_hint.dart';
export 'src/theater/nouveau_captions.dart';
export 'src/theater/nouveau_cinema_controls.dart';
export 'src/theater/nouveau_cinema_episodes.dart';
export 'src/theater/nouveau_cinema_frame.dart';
export 'src/theater/nouveau_cinema_hud.dart';
export 'src/theater/nouveau_cinema_inputs.dart';
export 'src/theater/nouveau_cinema_number.dart';
export 'src/theater/nouveau_cinema_panel.dart';
export 'src/theater/nouveau_cinema_seek_bar.dart';
export 'src/theater/nouveau_cinema_seek_hud.dart';
export 'src/theater/nouveau_theater_chrome.dart';
export 'src/theater/nouveau_theater_console.dart';
export 'src/theater/nouveau_theater_sources.dart';
export 'src/theme/nouveau_contrast.dart';
export 'src/theme/nouveau_dual_token_editor.dart';
export 'src/theme/nouveau_metrics.dart';
export 'src/theme/nouveau_oklch.dart';
export 'src/theme/nouveau_ornaments.dart';
export 'src/theme/nouveau_palette.dart';
export 'src/theme/nouveau_signature.dart';
export 'src/theme/nouveau_theme.dart';
