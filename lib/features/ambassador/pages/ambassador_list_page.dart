import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/features/ambassador/pages/ambassador_form_page.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';

class AmbassadorListPage extends StatefulWidget {
  final Function(BuildContext context, Ambassador ambassador)?
      onSelectAmbassador;

  const AmbassadorListPage({super.key, this.onSelectAmbassador});

  @override
  State<AmbassadorListPage> createState() => _AmbassadorListPageState();
}

class _AmbassadorListPageState extends State<AmbassadorListPage> {
  late final AmbassadorProvider ambassadorProvider;

  @override
  void initState() {
    super.initState();

    ambassadorProvider =
        Provider.of<AmbassadorProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ambassadorProvider.loadAmbassadors();
    });
  }

  Future<void> openAmbassadorForm(Ambassador ambassador) async {
    final formData = await Navigator.of(context).push(
      SlideRightRoute(
        page: AmbassadorFormPage(ambassador: ambassador),
      ),
    );
    if (formData != null && formData['needsUpdate']) {
      ambassadorProvider.loadAmbassadors();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: DefaultAppBar(
        backgroundColor: colorScheme.surface,
        title: localization!.ambassors,
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          margin: const EdgeInsets.only(top: 20),
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: ambassadorProvider.loadAmbassadors,
                  child: Consumer<AmbassadorProvider>(
                    builder: (ctx, provider, child) {
                      switch (provider.state) {
                        case LoadingState.loading:
                          return const Center(
                              child: CircularProgressIndicator());

                        case LoadingState.loaded:
                          if (provider.filteredAmbassadors == null ||
                              provider.filteredAmbassadors!.isEmpty) {
                            return Center(
                              child: Text(
                                localization.noAmbassadors,
                                style: textTheme.bodyLarge!.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            );
                          } else {
                            return ListView.builder(
                              itemCount: provider.filteredAmbassadors!.length,
                              itemBuilder: (context, index) {
                                final ambassador =
                                    provider.filteredAmbassadors![index];
                                return GestureDetector(
                                  onTap: () async {
                                    return widget.onSelectAmbassador != null
                                        ? widget.onSelectAmbassador!(
                                            context,
                                            ambassador,
                                          )
                                        : await openAmbassadorForm(ambassador);
                                  },
                                  child: ListTile(
                                    title: Text(
                                      ambassador.email,
                                      style: textTheme.titleSmall!.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.arrow_forward_ios,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                );
                              },
                            );
                          }

                        case LoadingState.error:
                          return Center(
                            child: Text(localization.errorLoadingAmbassadors),
                          );

                        case LoadingState.initial:
                          return const SizedBox.shrink();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final formData = await Navigator.of(context).push(
            MaterialPageRoute(builder: (ctx) => const AmbassadorFormPage()),
          );
          if (formData != null && formData['needsUpdate']) {
            ambassadorProvider.loadAmbassadors();
          }
        },
        child: const Icon(Iconsax.add),
      ),
    );
  }
}
