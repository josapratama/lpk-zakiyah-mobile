import 'package:flutter/material.dart';

class InviteFriendsPage extends StatefulWidget {
  @override
  _InviteFriendsPageState createState() => _InviteFriendsPageState();
}

class _InviteFriendsPageState extends State<InviteFriendsPage> {
  List<String> friends = [
    'Andi',
    'Budi',
    'Caca',
    'Dina',
    'Eka',
    'Faris',
  ];

  List<String> filteredFriends = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredFriends = List.from(friends);
    _searchController.addListener(_filterFriends);
  }

  // Filter friends based on search query
  void _filterFriends() {
    setState(() {
      filteredFriends = friends
          .where((friend) =>
              friend.toLowerCase().contains(_searchController.text.toLowerCase()))
          .toList();
    });
  }

  // Logic for inviting a friend (printing their name for now)
  void _inviteFriend(String friendName) {
    print('Undang $friendName');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Undang Teman'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari teman...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredFriends.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(filteredFriends[index]),
                  trailing: IconButton(
                    icon: Icon(Icons.person_add_alt_sharp),
                    onPressed: () => _inviteFriend(filteredFriends[index]),
                    tooltip: 'Undang Teman',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
