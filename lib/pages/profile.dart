import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symface/model/user.dart';
import 'package:symface/provider/user_provider.dart';
import 'package:symface/widgets/utils.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    updateData();

    super.initState();
  }

  updateData() async {
    UserProvider userProvider = Provider.of(context, listen: false);
    await userProvider.refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    UserProfile? userData = Provider.of<UserProvider>(context).getUser;
    if (userData != null) {
      return Scaffold(
        appBar: getDefaultAppBar(
          ctx: context,
          title: "Perfil",
          actions: [
            IconButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              icon: const Icon(Icons.logout),
            )
          ],
        ),
        body: Center(
          child:
              Text(userData.name, style: const TextStyle(color: Colors.white)),
        ),
      );
    } else {
      return const Center(child: CircularProgressIndicator());
    }
  }
}
