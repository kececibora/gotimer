import 'package:flutter/material.dart';
import 'package:gotimer/services/kento_promo.dart';
import 'package:gotimer/translate/translate.dart';
import 'package:gotimer/ui/app_colors.dart';
import 'package:gotimer/ui/app_dimens.dart';
import 'package:gotimer/ui/app_text_styles.dart';
import 'package:gotimer/widgets/change_lang_widgets.dart';
import 'package:gotimer/widgets/fantasy_components.dart';

/// Kento'nun uygulama ikonu: köşeleri ~%22 yuvarlatılmış, kenarlık/gölge yok.
class KentoIcon extends StatelessWidget {
  final double size;
  const KentoIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        KentoPromo.iconAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// Bilgi ekranındaki kalıcı satır: "Diğer uygulamalarım" başlığı + Kento.
class KentoInfoSection extends StatelessWidget {
  final String languageCode;
  const KentoInfoSection({super.key, required this.languageCode});

  @override
  Widget build(BuildContext context) {
    final lang = languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(color: AppColors.brass.withValues(alpha: 0.25), height: 1),
        const SizedBox(height: AppDimens.gap16),
        Text(
          AppStrings.t(lang, 'kentoOtherApps').toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppDimens.gap10),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const ValueKey('kento_info_row'),
            borderRadius: BorderRadius.circular(AppDimens.radius12),
            onTap: KentoPromo.openStore,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const KentoIcon(size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kento',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.parchment,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.t(lang, 'kentoInfoLine'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kento tanıtım dialogu: büyük ikon, başlık, üç adımlık akış
/// (fotoğraf/video → SGF → yapay zekâ), çevrimdışı vurgusu ve tek ana düğme.
Future<void> showKentoPromoDialog(BuildContext context, String lang) async {
  await KentoPromo.markShown();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: true, // dışarı dokunmak = "Şimdi değil"
    builder: (dCtx) {
      return Dialog(
        key: const ValueKey('kento_promo_dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.panelDeep,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.brass.withValues(alpha: 0.35),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 26,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KentoIcon(size: 88),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.t(lang, 'kentoPromoHeadline'),
                      key: const ValueKey('kento_promo_headline'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display(
                        fontSize: 22,
                        letterSpacing: 0.4,
                      ).copyWith(color: AppColors.parchment, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.t(lang, 'kentoPromoFrom'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _KentoStep(
                          icon: Icons.photo_camera_rounded,
                          label: AppStrings.t(lang, 'kentoStepCapture'),
                        ),
                        const _KentoArrow(),
                        _KentoStep(
                          icon: Icons.grid_on_rounded,
                          label: AppStrings.t(lang, 'kentoStepSgf'),
                        ),
                        const _KentoArrow(),
                        _KentoStep(
                          icon: Icons.auto_awesome_rounded,
                          label: AppStrings.t(lang, 'kentoStepAi'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FantasyChip(
                      key: const ValueKey('kento_promo_offline'),
                      accent: AppColors.brass,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 18,
                            color: AppColors.brass,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              AppStrings.t(lang, 'kentoOffline'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.parchment,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FantasyPrimaryButton(
                        key: const ValueKey('kento_promo_open'),
                        onPressed: () {
                          Navigator.of(dCtx).pop();
                          KentoPromo.openStore();
                        },
                        child: Text(AppStrings.t(lang, 'kentoPromoOpen')),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          key: const ValueKey('kento_promo_later'),
                          onPressed: () => Navigator.of(dCtx).pop(),
                          child: Text(
                            AppStrings.t(lang, 'kentoPromoLater'),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.parchmentSoft,
                            ),
                          ),
                        ),
                        Flexible(
                          child: TextButton(
                            key: const ValueKey('kento_promo_today'),
                            onPressed: () {
                              Navigator.of(dCtx).pop();
                              KentoPromo.snoozeToday();
                            },
                            child: Text(
                              AppStrings.t(lang, 'kentoPromoToday'),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Sağ üst çarpı = "Şimdi değil"
              Positioned(
                top: 6,
                right: 6,
                child: IconButton(
                  key: const ValueKey('kento_promo_close'),
                  tooltip: AppStrings.t(lang, 'kentoPromoLater'),
                  onPressed: () => Navigator.of(dCtx).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _KentoStep extends StatelessWidget {
  final IconData icon;
  final String label;
  const _KentoStep({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FantasyIconSurface(icon: icon, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: AppColors.parchmentSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _KentoArrow extends StatelessWidget {
  const _KentoArrow();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Icon(
      Icons.arrow_forward_rounded,
      size: 18,
      color: AppColors.brass.withValues(alpha: 0.7),
    ),
  );
}

/// Ana ekranı sarar: ilk açılışta ve ana ekran yeniden göründüğünde
/// (oynanmış bir maçtan dönüşte) Kento dialogunu açar.
class KentoPromoHost extends StatefulWidget {
  final Widget child;
  const KentoPromoHost({super.key, required this.child});

  @override
  State<KentoPromoHost> createState() => _KentoPromoHostState();
}

class _KentoPromoHostState extends State<KentoPromoHost> with RouteAware {
  ModalRoute<void>? _route;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLaunch());
  }

  Future<void> _checkLaunch() async {
    if (!await KentoPromo.checkLaunch()) return;
    // Ana ekran otursun, sonra göster.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted || _showing || _route?.isCurrent != true) return;
    _showing = true;
    await showKentoPromoDialog(context, AppLanguage.current);
    _showing = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route && route is ModalRoute<void>) {
      if (_route != null) KentoPromo.routeObserver.unsubscribe(this);
      _route = route;
      KentoPromo.routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    KentoPromo.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    if (!KentoPromo.pending.value || _showing) return;
    // Geri dönüş animasyonu bitsin, sonra göster.
    Future<void>.delayed(const Duration(milliseconds: 450), () async {
      if (!mounted || !KentoPromo.pending.value || _showing) return;
      if (_route?.isCurrent != true) return;
      _showing = true;
      await showKentoPromoDialog(context, AppLanguage.current);
      _showing = false;
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
