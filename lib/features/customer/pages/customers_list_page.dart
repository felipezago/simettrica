import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/customer/pages/customer_form_page.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class CustomersList extends StatefulWidget {
  final Function(BuildContext context, Customer customer)? onSelectCustomer;
  final bool hasIcon;

  const CustomersList({super.key, this.onSelectCustomer, this.hasIcon = true});

  @override
  State<CustomersList> createState() => _CustomersListState();
}

class _CustomersListState extends State<CustomersList> {
  TextEditingController searchQuery = TextEditingController();

  late final CustomerProvider customerProvider;

  @override
  void initState() {
    super.initState();

    customerProvider = Provider.of<CustomerProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await customerProvider.loadCustomers();
    });

    AnalyticsService.logScreenView(screenName: 'customer_list_page');
  }

  CircleAvatar getProfilePicture(Customer customer) {
    Widget? child;
    ImageProvider? img;

    if (customer.profilePicture != null) {
      img = Image.memory(base64Decode(customer.profilePicture!)).image;
    } else {
      child = Text(customer.name[0]);
    }

    return CircleAvatar(backgroundImage: img, child: child);
  }

  Future<void> openCustomerForm(Customer customer) async {
    final formData = await Navigator.of(context).push(
      SlideRightRoute(
        page: CustomerFormPage(
          customer: customer,
        ),
      ),
    );
    if (formData != null && formData['needsUpdate']) {
      customerProvider.loadCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: colorScheme.brightness,
      ),
    );

    final bool isAnonymous = context.read<UserProvider>().isAnonymous;
    if (isAnonymous) {
      return Scaffold(
        appBar: DefaultAppBar(
          backgroundColor: colorScheme.surface,
          title: localization!.customers,
          titleColor: colorScheme.primary,
          leading: widget.hasIcon
              ? Icon(Icons.person, color: colorScheme.primary, size: 24)
              : null,
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_outlined,
                      size: 64,
                      color: colorScheme.onSurface.withValues(alpha: 0.4)),
                  const SizedBox(height: 24),
                  Text(
                    localization.customersAnonymousTitle,
                    style: textTheme.titleMedium!
                        .copyWith(color: colorScheme.onSurface),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    localization.customersAnonymousBody,
                    style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context)
                        .push(SlideRightRoute(page: LoginPage())),
                    style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary),
                    icon: Icon(Icons.person_add, color: Colors.white),
                    label: Text(localization.login),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: DefaultAppBar(
        backgroundColor: colorScheme.surface,
        title: localization!.customers,
        titleColor: colorScheme.primary,
        leading: widget.hasIcon
            ? Icon(
                Icons.person,
                color: colorScheme.primary,
                size: 24,
              )
            : null,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          margin: const EdgeInsets.only(top: 20),
          child: Column(
            children: [
              TextFormField(
                controller: searchQuery,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
                onChanged: customerProvider.searchCustomers,
                decoration: InputDecoration(
                  hintText: localization.search,
                  hintStyle: TextStyle(color: colorScheme.onSurface),
                  labelStyle: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: colorScheme.onSurface),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: colorScheme.onSurface),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                    ),
                  ),
                  prefixIcon: Icon(Icons.search, color: colorScheme.onSurface),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear, color: colorScheme.onSurface),
                    onPressed: () {
                      searchQuery.text = '';
                      customerProvider.searchCustomers(searchQuery.text);
                    },
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: customerProvider.loadCustomers,
                  child: Consumer<CustomerProvider>(
                    builder: (ctx, provider, child) {
                      switch (provider.state) {
                        case LoadingState.loading:
                          return const Center(
                              child: CircularProgressIndicator());

                        case LoadingState.loaded:
                          if (provider.filteredCustomers == null ||
                              provider.filteredCustomers!.isEmpty) {
                            return Center(
                              child: Text(
                                localization.noCustomer,
                                style: textTheme.bodyLarge!.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            );
                          } else {
                            return ListView.builder(
                              itemCount: provider.filteredCustomers!.length,
                              itemBuilder: (context, index) {
                                final customer =
                                    provider.filteredCustomers![index];
                                return GestureDetector(
                                  onTap: () async {
                                    return widget.onSelectCustomer != null
                                        ? widget.onSelectCustomer!(
                                            context,
                                            customer,
                                          )
                                        : await openCustomerForm(customer);
                                  },
                                  child: ListTile(
                                    leading: getProfilePicture(customer),
                                    title: Text(
                                      customer.name,
                                      style: textTheme.titleSmall!.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    subtitle: customer.phone != null
                                        ? Text(
                                            customer.phone!,
                                            style:
                                                textTheme.bodySmall!.copyWith(
                                              color: colorScheme.onSurface,
                                            ),
                                          )
                                        : null,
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
                            child: Text(localization.errorLoadingCustomers),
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
            MaterialPageRoute(builder: (ctx) => const CustomerFormPage()),
          );
          if (formData != null && formData['needsUpdate']) {
            customerProvider.loadCustomers();
          }
        },
        child: const Icon(Iconsax.add),
      ),
    );
  }
}
