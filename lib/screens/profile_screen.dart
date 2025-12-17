import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart'; // Assuming this path is correct
import 'notes_screen.dart'; // Assuming this path is correct

// --- CONVERTED TO STATEFULWIDGET ---
class ProfileScreen extends StatefulWidget {
  final String firstName;
  final String? middleName;
  final String lastName;
  final String email;
  final String phoneNo;
  final List<dynamic> assignments; // Dynamic to handle map or string lists

  const ProfileScreen({
    super.key,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.email,
    required this.phoneNo,
    required this.assignments,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // --- STATE VARIABLES --- (KEPT AS-IS)
  bool _isEditing = false;
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final middle = (widget.middleName != null && widget.middleName!.isNotEmpty) ? ' ${widget.middleName}' : '';
    final fullName = '${widget.firstName}$middle ${widget.lastName}';

    _fullNameController = TextEditingController(text: fullName);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phoneNo);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
  // -----------------------

  // --- Toggle Editing State and Save Logic --- (KEPT AS-IS)
  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
    if (!_isEditing) {
      _saveDetails();
    }
  }

  void _saveDetails() {
    // 1. Database Update (Simulated): Send updated data to your backend
    //    * Full Name: _fullNameController.text
    //    * Phone: _phoneController.text
    
    // Note on Email: Since Email is usually the primary key, changing it often requires
    // Firebase re-authentication, hence why it's marked read-only in the UI.

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Profile details updated locally (Name: ${_fullNameController.text}, Phone: ${_phoneController.text}).',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  // --- Logout Method --- (KEPT AS-IS)
  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        // Navigate to LoginScreen and remove all previous routes
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out. Try again: $e')),
        );
      }
    }
  }

  // --- Navigation Methods --- (KEPT AS-IS)
  void _navigateToNotes(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NotesScreen(),
      ),
    );
  }

  // --- Widget for Editable Details (TextFormField) --- (KEPT AS-IS)
  Widget _buildEditableDetail({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    bool isEditable = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.indigo.shade600),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
          TextFormField(
            controller: controller,
            readOnly: !_isEditing || !isEditable,
            keyboardType: title == 'Phone Number' ? TextInputType.phone : TextInputType.text,
            style: TextStyle(
              fontSize: 18,
              color: isEditable ? Colors.black : Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.only(left: 35, top: 8, bottom: 8),
              border: InputBorder.none,
              hintText: 'Enter $title',
              filled: _isEditing && isEditable,
              fillColor: isEditable ? Colors.indigo.shade50.withOpacity(0.5) : Colors.transparent,
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  // --- Widget for Assignment Tile --- (SLIGHTLY ENHANCED UI)
  Widget _buildAssignmentTile({
    required String className,
    required String division,
    required String subject,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: Colors.white,
      child: ListTile(
        leading: Icon(Icons.class_, color: Colors.indigo.shade600),
        title: Text(
          subject,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.green.shade700,
          ),
        ),
        subtitle: Text(
          '$className | Div: $division',
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }

  // --- NEW LOGOUT BUTTON WIDGET ---
  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: ElevatedButton.icon(
        onPressed: () => _logout(context),
        icon: const Icon(Icons.exit_to_app, size: 28),
        label: const Text(
          'LOGOUT',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.red.shade600,
          minimumSize: const Size(double.infinity, 55), // Full width, tall button
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
        ),
      ),
    );
  }

  // --- BUILD METHOD (UPDATED UI) ---
  @override
  Widget build(BuildContext context) {
    final displayFirstName = widget.firstName;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          // 1. Notes Icon
          IconButton(
            icon: const Icon(Icons.note_alt_outlined),
            onPressed: () => _navigateToNotes(context),
            tooltip: 'My Notes',
          ),
          // 2. Edit/Save Icon (Primary Action)
          IconButton(
            icon: Icon(
              _isEditing ? Icons.save : Icons.edit,
              color: Colors.white,
            ),
            onPressed: _toggleEdit,
            tooltip: _isEditing ? 'Save Changes' : 'Edit Profile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Profile Header ---
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.indigo.shade700,
                    child: Text(
                      displayFirstName.isNotEmpty ? displayFirstName[0].toUpperCase() : 'F',
                      style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Welcome, $displayFirstName!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.indigo.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Faculty Member',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- Contact Information Card ---
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Contact Information',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
                          ),
                          Text(
                            _isEditing ? 'Editing Mode' : 'Read Only',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: _isEditing ? Colors.green.shade700 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    _buildEditableDetail(
                      title: 'Full Name',
                      controller: _fullNameController,
                      icon: Icons.person_outline,
                    ),
                    _buildEditableDetail(
                      title: 'Email ID',
                      controller: _emailController,
                      icon: Icons.alternate_email,
                      isEditable: false,
                    ),
                    _buildEditableDetail(
                      title: 'Phone Number',
                      controller: _phoneController,
                      icon: Icons.phone_android,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Teaching Assignments Section ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Teaching Assignments (${widget.assignments.length})',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
              ),
            ),

            // --- Assignment List ---
            if (widget.assignments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                child: Text(
                  'No assignments currently listed. Contact the administrator to update your teaching load.',
                  style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade600),
                ),
              )
            else
              // Use Column/ListView for mapping assignments
              Column(
                children: widget.assignments.map((assignment) {
                  // Logic to safely parse assignment object (KEPT AS-IS)
                  String className = 'N/A';
                  String division = 'N/A';
                  String subject = 'N/A';

                  if (assignment is Map<String, dynamic> &&
                      assignment.containsKey('class') &&
                      assignment.containsKey('division') &&
                      assignment.containsKey('subject')) {
                    className = assignment['class'] ?? 'N/A';
                    division = assignment['division'] ?? 'N/A';
                    subject = assignment['subject'] ?? 'N/A';
                  } else {
                    final parts = assignment.toString().split(' - ');
                    className = parts.length > 0 ? parts[0] : 'N/A';
                    division = parts.length > 1 ? parts[1] : 'N/A';
                    subject = parts.length > 2 ? parts[2] : assignment.toString();
                  }
                  
                  return _buildAssignmentTile(
                    className: className,
                    division: division,
                    subject: subject,
                  );
                }).toList(),
              ),

            const SizedBox(height: 30),

            // --- Logout Button (New Distinct Design) ---
            _buildLogoutButton(context),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}