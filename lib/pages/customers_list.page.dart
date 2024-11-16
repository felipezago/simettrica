import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/customer_form.page.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CustomersList extends StatefulWidget {
  final Function(BuildContext context, Customer customer)? onSelectCustomer;

  const CustomersList({super.key, this.onSelectCustomer});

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
    customerProvider.loadCustomers();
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
    AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.customers,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          margin: const EdgeInsets.only(top: 20),
          child: Column(
            children: [
              TextFormField(
                controller: searchQuery,
                onChanged: customerProvider.searchCustomers,
                decoration: InputDecoration(
                  hintText: localization.search,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.white,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.deepPurple,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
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
                            return Center(child: Text(localization.noCustomer));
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
                                    title: Text(customer.name),
                                    subtitle: Text(customer.phone),
                                    trailing:
                                        const Icon(Icons.arrow_forward_ios),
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
                        default:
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
