import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/customers_list.page.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/widgets/connected_overlay_lines.dart';
import 'package:simettrica/widgets/overlay_line.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:loader_overlay/loader_overlay.dart';

class SymmetryAnalyzer extends StatefulWidget {
  final String img;
  final Customer? customer;

  const SymmetryAnalyzer({super.key, required this.img, this.customer});

  @override
  State<SymmetryAnalyzer> createState() => _SymmetryAnalyzerState();
}

class _SymmetryAnalyzerState extends State<SymmetryAnalyzer> {
  final key = GlobalKey();
  double _rotationAngle = 0.0;
  bool freezeImage = false;

  Customer? customer = Customer(name: "teste", phone: "456456");

  @override
  void initState() {
    customer = widget.customer;
    super.initState();
  }

  void rotateImage() {
    setState(() {
      _rotationAngle += 90.0;
      if (_rotationAngle == 360.0) {
        _rotationAngle = 0.0;
      }
    });
  }

  void saveImage() async {
    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final image = await boundary?.toImage();
    final byteData = await image?.toByteData(format: ImageByteFormat.png);

    final imageBytes = byteData?.buffer.asUint8List();
    if (imageBytes != null && key.currentContext != null && mounted) {
      final CustomerProvider customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      if (customer != null) {
        final CustomerImage customerImg =
            CustomerImage(image: base64Encode(imageBytes));
        await customerProvider.saveImage(customer!.uid!, customerImg);
      }

      Gal.putImageBytes(imageBytes);

      loaderOverlay.hide();
      navigator.pop();
      messenger.showSnackBar(getSuccessSnackBar("Image saved successfully!"));
    }
  }

  void chooseCustomer() async {
    final selectedCustomer = await Navigator.of(context).push(
      SlideRightRoute(
        page: CustomersList(
          onSelectCustomer: (BuildContext ctx, Customer customer) =>
              Navigator.of(ctx).pop(customer),
        ),
      ),
    );
    setState(() => customer = selectedCustomer);
  }

  GestureDetector getProfilePicture(Customer customer) {
    Widget? child;
    ImageProvider? img;

    if (customer.profilePicture != null) {
      img = Image.memory(base64Decode(customer.profilePicture!)).image;
    } else {
      child = Text(
        customer.name[0],
        style: TextStyle(fontSize: 16),
      );
    }

    return GestureDetector(
      onTap: chooseCustomer,
      child: CircleAvatar(
        backgroundImage: img,
        radius: 16,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: "",
        actions: [
          Visibility(
            visible: customer == null,
            child: Expanded(
              flex: 2,
              child: IconButton(
                icon: const Icon(Icons.person_add_alt),
                onPressed: chooseCustomer,
              ),
            ),
          ),
          if (customer != null)
            Expanded(
              flex: 2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  getProfilePicture(customer!),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: chooseCustomer,
                    child: Text(
                      customer!.name,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: RepaintBoundary(
              key: key,
              child: ClipRect(
                child: Stack(
                  children: [
                    PhotoView.customChild(
                      minScale: PhotoViewComputedScale.covered,
                      maxScale: PhotoViewComputedScale.covered * 3,
                      disableGestures: freezeImage,
                      enableRotation: true,
                      child: Transform.rotate(
                        angle: _rotationAngle * pi / 180,
                        child: Image.memory(base64Decode(widget.img)),
                      ),
                    ),
                    const ConnectedOverlayLines(),
                    const OverlayLine(position: 150),
                    const OverlayLine(position: 200),
                    const OverlayLine(position: 250),
                    const OverlayLine(position: 300, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.black.withOpacity(0.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.rotate_90_degrees_ccw_sharp),
                  onPressed: rotateImage,
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.snowflake),
                  color: freezeImage
                      ? Colors.white
                      : Theme.of(context).colorScheme.primary,
                  onPressed: () {
                    setState(() {
                      freezeImage = !freezeImage;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.floppyDisk),
                  onPressed: saveImage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
