/// Shiori (栞) UI component library for `SXP-Simon/shiori`.
///
/// Includes:
/// - **Theme & Palettes**: [BotanicalPalette], [NouveauColors], [NouveauPalette],
///   [NouveauMotion], [NouveauThemeExtension], [NouveauContextX], [buildNouveauTheme]
/// - **Ornaments**: [NouveauWaveDivider], [NouveauArchFrame], [NouveauVineCard],
///   [NouveauVineButton], [ShioriCrest], [ShioriCrestPainter], [NouveauBotanicalOrb],
///   [ShioriWordmark], [NouveauSprig]
/// - **Prism Primitives**: [PrismPress], [PrismGlassSurface], [PrismGlassDock],
///   [NouveauGlassCircleButton], [PillOption], [PrismSegmentedPill],
///   [PrismGlyphBadge], [PrismSectionHeader], [NouveauNoticeBanner], [PrismGroupedCard], [PrismListRow],
///   [PlayingWaveBars], [NouveauDragScroll], [NouveauNetworkImage], [NouveauStreamingShimmer],
///   [NouveauSkeletonLine], [NouveauImageReveal], [NouveauEmptyImageFrame], [NouveauBotanicalPlaceholder]
/// - **Pills**: [NouveauTokenPill], [NouveauFactPill], [NouveauSectionLinkPill],
///   [NouveauSelectablePill], [NouveauDayPillItem], [NouveauDayPillStrip]
/// - **Navigation & Search**: [NouveauAdaptiveShell], [NouveauTabs], [NouveauScrollStrip],
///   [NouveauSelectPill], [NouveauSearchBar],
///   [NouveauCapsuleIconButton], [NouveauFilterCapsuleButton],
///   [NouveauGoldSpinActionButton], [NouveauFilterOption],
///   [NouveauFilterGroupData], [NouveauLabeledFilterRow], [NouveauFilterPanel]
/// - **Cards & Timeline**: [NouveauPosterLayout], [NouveauPosterCard], [AnimePosterCard],
///   [NouveauAudioDualBadge], [ResumeBackdropCard], [NouveauResumeCard],
///   [NouveauHeroSlide], [NouveauHeroSpotlightCarousel], [RankMedallion],
///   [NouveauRankingRowCard], [NouveauVineTimelineRow]
/// - **Detail**: [NouveauDetailHeroHeader], [NouveauSeasonItem],
///   [NouveauSeasonStrip], [NouveauExpandableText], [NouveauEpisodeItem],
///   [NouveauEpisodePillGrid]
/// - **Overlays & States**: [NouveauGlassBottomSheet],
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
///   [NouveauCinemaInfoOverlay],
///   [NouveauTheaterDesktopBar]
library;

export 'src/cards/nouveau_catalog_tile.dart';
export 'src/cards/nouveau_collection_card.dart';
export 'src/cards/nouveau_identity_details.dart';
export 'src/cards/nouveau_activity_calendar.dart';
export 'src/cards/nouveau_article.dart';
export 'src/cards/nouveau_cast.dart';
export 'src/cards/nouveau_distribution.dart';
export 'src/cards/nouveau_download_library.dart';
export 'src/cards/nouveau_download_picker.dart';
export 'src/cards/nouveau_hero_carousel.dart';
export 'src/cards/nouveau_history_card.dart';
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
export 'src/cards/nouveau_thread_feed.dart';
export 'src/cards/nouveau_vine_timeline.dart';
export 'src/cards/resume_backdrop_card.dart';
export 'src/detail/nouveau_detail_hero_header.dart';
export 'src/detail/nouveau_episode_pill_grid.dart';
export 'src/detail/nouveau_episode_row.dart';
export 'src/detail/nouveau_expandable_text.dart';
export 'src/detail/nouveau_fact_highlights.dart';
export 'src/detail/nouveau_season_strip.dart';
export 'src/navigation/nouveau_adaptive_shell.dart';
export 'src/navigation/nouveau_actions.dart';
export 'src/navigation/nouveau_page.dart';
export 'src/navigation/nouveau_option_picker.dart';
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
export 'src/primitives/nouveau_choice_card.dart';
export 'src/primitives/nouveau_chip.dart';
export 'src/primitives/nouveau_content_blocks.dart';
export 'src/primitives/nouveau_drag_scroll.dart';
export 'src/primitives/nouveau_fields.dart';
export 'src/primitives/nouveau_text.dart';
export 'src/primitives/nouveau_feedback_controls.dart';
export 'src/primitives/nouveau_inline_image.dart';
export 'src/primitives/nouveau_network_image.dart';
export 'src/primitives/nouveau_pills.dart';
export 'src/primitives/nouveau_progress.dart';
export 'src/primitives/nouveau_rows.dart';
export 'src/primitives/prism_glass_bar.dart';
export 'src/primitives/prism_grouped_sliver.dart';
export 'src/primitives/prism_kits.dart';
export 'src/primitives/prism_press.dart';
export 'src/primitives/prism_segmented_pill.dart';
export 'src/search/nouveau_filter_panel.dart';
export 'src/search/nouveau_active_filter.dart';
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
export 'src/theme/nouveau_ornaments.dart';
export 'src/theme/nouveau_palette.dart';
export 'src/theme/nouveau_metrics.dart';
export 'src/theme/nouveau_signature.dart';
export 'src/theme/nouveau_theme.dart';
