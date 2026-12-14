import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MemberSelectionScreen extends StatelessWidget {
  final int coachId;

  const MemberSelectionScreen({super.key, required this.coachId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent, // Blue color for the AppBar
        title: const Text('Select Member'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Member>>(
        future: _fetchMembers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          } else if (snapshot.hasError) {
            return _buildErrorState(snapshot.error);
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          } else {
            final members = snapshot.data!;
            return _buildMembersList(members, context);
          }
        },
      ),
    );
  }

  // Fetch members from the server
  Future<List<Member>> _fetchMembers() async {
    final response = await http.get(Uri.parse('https://gymsync.helioho.st/script/get_user.php?coach_id=$coachId'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Member.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load members');
    }
  }

  // Loading state
  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  // Error state
  Widget _buildErrorState(Object? error) {
    return Center(
      child: Text('Error loading members: $error', style: const TextStyle(color: Colors.red)),
    );
  }

  // Empty state
  Widget _buildEmptyState() {
    return const Center(
      child: Text('No members found.', style: TextStyle(fontSize: 18, color: Colors.grey)),
    );
  }

  // List of members
  Widget _buildMembersList(List<Member> members, BuildContext context) {
    return ListView.builder(
      itemCount: members.length,
      itemBuilder: (context, index) {
        return _buildMemberCard(members[index], context);
      },
    );
  }

  // Member card design with profile picture and elevated card style
  Widget _buildMemberCard(Member member, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context, member.id); // Return selected member ID
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        elevation: 5.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: CircleAvatar(
            radius: 30.0,
            backgroundColor: Colors.blueAccent,
            backgroundImage: member.profilePictureUrl != null && member.profilePictureUrl!.isNotEmpty
                ? NetworkImage(member.profilePictureUrl!) // Use profile picture if available
                : null, // If no profile picture, backgroundImage will be null
            child: member.profilePictureUrl == null || member.profilePictureUrl!.isEmpty
                ? const Icon(
                    Icons.account_circle,
                    size: 40.0,
                    color: Colors.white,
                  )
                : null, // Show default icon if no profile picture
          ),
          title: Text(
            member.username,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.blueAccent,
          ),
        ),
      ),
    );
  }
}

// Member model
class Member {
  final int id;
  final String username;
  final String? profilePictureUrl;

  Member({required this.id, required this.username, this.profilePictureUrl});

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['member_id'] ?? 0,
      username: json['username'] ?? 'Unknown',
      profilePictureUrl: json['profile_picture'], // Assuming this field is present in the response
    );
  }
}
