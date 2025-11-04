import 'package:fitme_app/models/user.dart';
import 'package:fitme_app/providers/auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AddPersonalData extends StatefulWidget {
  const AddPersonalData({Key? key}) : super(key: key);

  @override
  State<AddPersonalData> createState() => _AddPersonalDataState();
}

class _AddPersonalDataState extends State<AddPersonalData> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fNameController = TextEditingController();
  final TextEditingController lNameController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController birthController = TextEditingController();

  var weightUnit = 'KG';

  DateTime birthday = DateTime.now();
  bool isLoading = false;

  Future saveData() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    UserData userData = UserData(
      fName: fNameController.text.trim(),
      lName: lNameController.text.trim(),
      weight: double.parse(weightController.text.trim()),
      weightUnit: weightUnit,
      height: double.parse(heightController.text.trim()),
      birthday: birthday,
      imageUrl: '',
    );
    setState(() {
      isLoading = true;
    });
    if (await Provider.of<Auth>(context, listen: false).saveData(context, userData) == true) {
      setState(() {
        isLoading = false;
      });
      Navigator.of(context).pushReplacementNamed('home');
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.transparent,
                          backgroundImage: Provider.of<Auth>(context).pickedImage == null
                              ? const AssetImage('assets/images/profile.png')
                              : FileImage(Provider.of<Auth>(context).pickedImage!)
                                  as ImageProvider,
                          radius: 60,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: Colors.orangeAccent),
                            child: IconButton(
                              onPressed: () {
                                Provider.of<Auth>(context, listen: false)
                                    .showSrcBottomSheet(context);
                                //_pickImage(ImageSource.gallery);
                              },
                              icon: const Icon(
                                Icons.add_a_photo,
                                size: 20,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  //First name
                  buildTextFormField(
                    controller: fNameController,
                    label: 'First name',
                    hintText: 'Enter your first name',
                    validator: (val) {
                      if (val!.length < 2) {
                        return 'Name is too short';
                      } else {
                        return null;
                      }
                    },
                  ),
                  const SizedBox(height: 28),
                  //Last name
                  buildTextFormField(
                    controller: lNameController,
                    label: 'Last name',
                    hintText: 'Enter your last name',
                    validator: (val) {
                      if (val!.length < 2) {
                        return 'Name is too short';
                      } else {
                        return null;
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  //height
                  buildTextFormField(
                    label: 'Height',
                    hintText: 'Enter your Height',
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val!.length < 2 || val.length > 3 || double.tryParse(val) == null) {
                        return 'Please enter a valid value';
                      } else {
                        return null;
                      }
                    },
                    controller: heightController,
                  ),
                  const SizedBox(height: 20),
                  //Weight
                  buildTextFormField(
                    label: 'Weight',
                    hintText: 'Enter your Weight',
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val!.length < 2 || val.length > 3 || double.tryParse(val) == null) {
                        return 'Please enter a valid value';
                      } else {
                        return null;
                      }
                    },
                    controller: weightController,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<String>(
                      groupValue: weightUnit,
                      children: {
                        'KG': buildSegment('KG'),
                        'LBS': buildSegment('LBS'),
                      },
                      onValueChanged: (newVal) {
                        setState(() {
                          weightUnit = newVal!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  //Birthday
                  buildTextFormField(
                    label: 'Birthday Date',
                    hintText: DateFormat('dd/MM/yyyy').format(birthday),
                    readOnly: true,
                    controller: birthController,
                    suffixIcon: IconButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          showDatePicker(
                            context: context,
                            initialDate: birthday,
                            firstDate: DateTime(DateTime.now().year - 150),
                            lastDate: DateTime.now(),
                          ).then((newDate) {
                            if (newDate != null) {
                              setState(() {
                                birthday = newDate;
                              });
                            }
                          });
                        },
                        icon: const Icon(
                          Icons.calendar_today,
                        )),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : saveData,
                      child: isLoading
                          ? const SizedBox(
                              width: 25,
                              height: 25,
                              child: CircularProgressIndicator(),
                            )
                          : const Text(
                              'Sign Up',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextFormField({
    required String label,
    TextInputType? keyboardType,
    String? hintText,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
    TextEditingController? controller,
    Widget? suffixIcon,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '    $label',
          style: const TextStyle(fontSize: 15, color: Colors.black),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            suffixIcon: suffixIcon,
            hintText: hintText,
          ),
          controller: controller,
          validator: validator,
          onSaved: onSaved,
          keyboardType: keyboardType,
          readOnly: readOnly,
        ),
      ],
    );
  }

  Widget buildSegment(String text) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: Text(
          text,
          style: const TextStyle(),
        ),
      );
}
