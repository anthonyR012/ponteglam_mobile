import 'package:flutter/material.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/config/utils/session_mode_util.dart';
import 'package:ponte_glam/config/utils/overlay_util.dart';
import 'package:ponte_glam/di/shared_imports.dart';
import 'package:ponte_glam/shared/model/headquarter_model.dart';
import 'package:ponte_glam/shared/model/user_model.dart';
import 'package:ponte_glam/shared/widgets/circle_image_profile_widget.dart';
import 'package:ponte_glam/src/supplier/home/ui/home_supplier_page.dart';
import 'package:ponte_glam/src/client/home/ui/home_page.dart';
import 'package:ponte_glam/shared/model/service_model.dart';
import 'package:ponte_glam/shared/widgets/modern_form_elements.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/shared/roles/domain/use_case/do_get_my_roles.dart';
import 'package:ponte_glam/src/worker/home/ui/home_worker_page.dart';

class PlaceSelectorMenu extends StatefulWidget {
  const PlaceSelectorMenu({
    super.key,
    required this.overlayController,
    required this.appLocalization,
    required this.user,
  });

  final OverlayController overlayController;
  final AppLocalizations appLocalization;
  final UserModel user;

  @override
  State<PlaceSelectorMenu> createState() => _PlaceSelectorMenuState();
}

class _PlaceSelectorMenuState extends State<PlaceSelectorMenu> {
  List<HeadquarterModel> _places = [];
  int? _idSelected;
  bool _isLoading = false;
  late UserMode _mode;
  int? _workerPlaceId;
  List<WorkerProfileModel> _workerProfiles = [];

  @override
  void initState() {
    _mode = SessionModeStore.mode;
    _idSelected =
        _mode == UserMode.owner ? SessionModeStore.ownerPlaceId : null;
    _workerPlaceId = SessionModeStore.workerPlaceId;
    _workerProfiles = getIt<SettingBloc>().roles.workerProfiles;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchMyHeadquarters();
      _refreshRoles();
    });
    super.initState();
  }

  Future<void> _refreshRoles() async {
    final result = await getIt<DoGetMyRoles>()();
    result.fold((_) {}, (roles) {
      if (mounted) setState(() => _workerProfiles = roles.workerProfiles);
    });
  }

  Future<void> _fetchMyHeadquarters() async {
    if (mounted) setState(() => _isLoading = true);

    final storage = getIt<IStorage>();
    final geoDevice = getIt<GeoDevice>();

    final params = ParamsDoGetServices(
      storage: storage,
      filter: const FilterServiceModel(mine: true),
      geoDevice: geoDevice,
    );

    final result = await getIt<DoGetServices>().call(params: params);

    result.fold(
      (failure) {
        if (mounted) setState(() => _isLoading = false);
      },
      (paginator) {
        if (mounted) {
          setState(() {
            _places = paginator.headquarters;
            _isLoading = false;
          });
        }
      },
    );
  }

  /// Returns one representative HeadquarterModel per company.
  /// Prefers the currently selected HQ; otherwise picks the first one found.
  List<HeadquarterModel> _groupedPlaces() {
    final Map<int, HeadquarterModel> seen = {};
    for (final place in _places) {
      final cid = place.companyId;
      if (cid == null) continue;
      if (!seen.containsKey(cid)) {
        seen[cid] = place;
      } else if (place.id == _idSelected) {
        // Prefer the currently active HQ as the representative
        seen[cid] = place;
      }
    }
    return seen.values.toList();
  }

  Future<void> _onClientSelected() async {
    await SessionModeStore.setClient();
    widget.overlayController.hide();
    if (mounted) context.pushReplacementNamed(HomePage.routeName);
  }

  Future<void> _onOwnerSelected(int id) async {
    await SessionModeStore.setOwner(id);
    widget.overlayController.hide();
    if (!mounted) return;
    final headquarterModel = _places.firstWhere(
      (element) => element.id == id,
      orElse: () => HeadquarterModel.empty(),
    );
    context.pushReplacementNamed(HomePageSupplier.routeName,
        extra: headquarterModel);
  }

  Future<void> _onWorkerSelected(WorkerProfileModel profile) async {
    await SessionModeStore.setWorker(profile.headquarterId);
    widget.overlayController.hide();
    if (mounted) {
      context.pushReplacementNamed(HomePageWorker.routeName,
          extra: profile.toJson());
    }
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, top: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: grayTextColorTheme,
              fontFamily: fontFamilyMontserrat,
            ),
          ),
        ),
        SizedBox(
          height: 125,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: items,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.appLocalization;
    final groupedPlaces = _groupedPlaces();

    return ModernFormCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ModernSectionHeader(title: l10n.sentenceSwitchRole),
            IconButton(
              onPressed: () => widget.overlayController.hide(),
              icon: const Icon(Icons.close_rounded, color: secondaryColorTheme),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Flexible(
          child: _isLoading
              ? const SizedBox(
                  height: 125,
                  child: Center(
                      child:
                          CircularProgressIndicator(color: primaryColorTheme)))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(l10n.placeSectionClient, [
                        _PlaceItem(
                          title: widget.user.fullName ?? '',
                          image: widget.user.picture,
                          isSelected: _mode == UserMode.client,
                          isPersonal: true,
                          onTap: _onClientSelected,
                        ),
                      ]),
                      if (groupedPlaces.isNotEmpty)
                        _buildSection(
                          l10n.placeSectionOwner,
                          groupedPlaces
                              .map((place) => _PlaceItem(
                                    title: place.companyInfo?.name ?? '',
                                    image: place.companyInfo?.imageUrl,
                                    isSelected: _mode == UserMode.owner &&
                                        _places
                                            .where((p) =>
                                                p.companyId == place.companyId)
                                            .any((p) => p.id == _idSelected),
                                    isCompany: true,
                                    onTap: () => _onOwnerSelected(place.id),
                                  ))
                              .toList(),
                        ),
                      if (_workerProfiles.isNotEmpty)
                        _buildSection(
                          l10n.placeSectionWorker,
                          _workerProfiles
                              .map((profile) => _PlaceItem(
                                    title:
                                        '${profile.companyName} · ${profile.headquarterName}',
                                    icon: Icons.content_cut_rounded,
                                    isSelected: _mode == UserMode.worker &&
                                        _workerPlaceId ==
                                            profile.headquarterId,
                                    onTap: () => _onWorkerSelected(profile),
                                  ))
                              .toList(),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _PlaceItem extends StatelessWidget {
  const _PlaceItem({
    required this.title,
    this.image,
    this.icon,
    this.isSelected = false,
    this.isCompany = false,
    this.isPersonal = false,
    required this.onTap,
  });

  final String title;
  final String? image;
  final IconData? icon;
  final bool isSelected;
  final bool isCompany;
  final bool isPersonal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 100,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColorTheme.withValues(alpha: 0.05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? primaryColorTheme : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon != null
                      ? CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              secondaryColorTheme.withValues(alpha: 0.12),
                          child: Icon(icon, color: secondaryColorTheme),
                        )
                      : CircleImageProfile(
                          size: 60,
                          showSubIcon: false,
                          typeSourceImage: TypeSourceImage.network,
                          imageMain: image,
                        ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color:
                          isSelected ? primaryColorTheme : secondaryColorTheme,
                      fontFamily: fontFamilyMontserrat,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isPersonal)
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColorTheme,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColorTheme.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'Personal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    fontFamily: fontFamilyMontserrat,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
