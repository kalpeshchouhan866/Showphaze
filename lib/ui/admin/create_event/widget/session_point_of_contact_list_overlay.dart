// import 'package:flutter/material.dart';
// import 'package:showphaze/widgets/colors.dart';

// OverlayEntry createOverlayEntry(BuildContext context) {
//     RenderBox renderBox = context.findRenderObject() as RenderBox;
//     var size = renderBox.size;

//     return OverlayEntry(
//       builder: (context) => Positioned(
//         width: size.width,
//         child: CompositedTransformFollower(
//           link: _layerLink,
//           offset: Offset(0, size.height + 5),
//           child: Material(
//             color: Colors.transparent,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: blackColor,
//                 borderRadius: BorderRadius.circular(5),
//                 border: Border.all(color: pinkColor),
//               ),
//               constraints: BoxConstraints(
//                 maxHeight: 200, // Limit dropdown height
//               ),
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 padding: EdgeInsets.zero,
//                 itemCount:
//                     buildYourEventController.sessionPointOfContactList.length,
//                 itemBuilder: (context, index) {
//                   final name = buildYourEventController
//                       .sessionPointOfContactList[index]['name'];
//                   return GestureDetector(
//                     onTap: () {
//                       sessionPointOfContact.text = name;
//                       sessionContactPhoneController.text =
//                           buildYourEventController
//                               .sessionPointOfContactList[index]['phone'];
//                       sessionNameFocusNode.unfocus();
//                     },
//                     child: ListTile(
//                       title: CustomText(
//                         text: name,
//                         textSize: 11,
//                         textColor: whiteColor,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }