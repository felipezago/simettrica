import 'package:extended_masked_text/extended_masked_text.dart';
import 'package:flutter/material.dart';
import 'package:symface/model/customer.dart';
import 'package:symface/services/customer_service.dart';
import 'package:symface/widgets/text_input_field.dart';
import 'package:symface/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CustomerFormPage extends StatefulWidget {
  final Customer? customer;

  const CustomerFormPage({super.key, this.customer});

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  final TextEditingController _nameController = TextEditingController();
  final MaskedTextController _phoneController =
      MaskedTextController(mask: '(00) 00000-0000');

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool editMode = false;
  bool get isCreate => widget.customer == null;

  @override
  void initState() {
    super.initState();

    if (!isCreate) {
      _nameController.text = widget.customer!.name;
      _phoneController.text = widget.customer!.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void createOrUpdateCustomer() async {
    if (!mounted) return;
    if (formKey.currentState == null) return;
    if (!formKey.currentState!.validate()) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    Customer customer;
    if (isCreate) {
      customer = Customer(
        name: _nameController.text,
        phone: _phoneController.text,
      );
    } else {
      customer = widget.customer!.copyWith(
        name: _nameController.text,
        phone: _phoneController.text,
      );
    }

    String? error = await CustomerService().createOrUpdate(customer);

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    String snackBarMessage;
    if (isCreate) {
      snackBarMessage = "Cliente criado com sucesso!";
    } else {
      snackBarMessage = "Cliente atualizado com sucesso!";
    }

    messenger.showSnackBar(getSuccessSnackBar(snackBarMessage));
    navigator.pop({'needsUpdate': true});
  }

  void _deleteCustomer() async {
    if (!mounted) return null;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    String? error;

    if (widget.customer?.uid != null) {
      error = await CustomerService().delete(widget.customer!.uid!);
    } else {
      error = "Invalid Customer";
    }

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return null;
    }

    messenger.showSnackBar(getSuccessSnackBar("Cliente removido com sucesso."));
    navigator.pop({'needsUpdate': true});
  }

  void deleteCustomer() async {
    final navContext = await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text("Confirmação"),
        content:
            const Text("Você tem certeza que deseja excluir esse cliente?"),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: _deleteCustomer,
            child: const Text("Sim"),
          ),
        ],
      ),
    );
    if (navContext != null && mounted) {
      Navigator.of(context).pop(navContext);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title:
            "${isCreate ? localization!.newStr("") : ""} ${localization!.customer}",
        actions: [
          Visibility(
            visible: isCreate || editMode,
            child: GestureDetector(
              onTap: createOrUpdateCustomer,
              child: const Icon(
                Icons.save,
                color: Colors.green,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Visibility(
            visible: editMode,
            child: GestureDetector(
              onTap: deleteCustomer,
              child: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
            ),
          ),
          Visibility(
            visible: !isCreate && !editMode,
            child: GestureDetector(
              onTap: () {
                setState(() => editMode = !editMode);
              },
              child: const Icon(Icons.edit),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Form(
                key: formKey,
                child: ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  key: const PageStorageKey<String>("customerForm"),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _nameController,
                        label: localization.name,
                        required: isCreate,
                        enabled: isCreate || editMode,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _phoneController,
                        label: localization.phone,
                        required: isCreate,
                        enabled: isCreate || editMode,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
