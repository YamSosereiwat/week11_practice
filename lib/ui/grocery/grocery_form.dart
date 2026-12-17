import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '/models/grocery.dart';

class GroceryForm extends StatefulWidget {
  const GroceryForm(this.grocery, {super.key});
  final Grocery? grocery;
  @override
  State<GroceryForm> createState() => _GroceryFormState();
}

class _GroceryFormState extends State<GroceryForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;

  String itemName = "";
  String quantityText = "";
  GroceryCategory itemCategory = GroceryCategory.fruit;

  @override
  void initState() {
    super.initState();
    if (widget.grocery != null) {
      itemName = widget.grocery!.name;
      quantityText = widget.grocery!.quantity.toString();
      itemCategory = widget.grocery!.category;
    }
    _nameController = TextEditingController(text: itemName);
    _quantityController = TextEditingController(text: quantityText);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  bool get showMessage => itemName.isNotEmpty;
  bool get isValueValid => itemName.length >= 5 && itemName.contains("ronan");

  String get messageText => isValueValid ? "Valid" : "5 chars min and should contain ronan";

  Color get messageColor => isValueValid ? Colors.green : Colors.red;

  // TODO Task 2.1 : add the quantity state + its validation (between 5 and 10)
  int? get parsedQuantity => int.tryParse(quantityText);
  bool get isQuantityValid => parsedQuantity != null && parsedQuantity! >= 5 && parsedQuantity! <= 10;
  bool get showQuantityMessage => quantityText.isNotEmpty;
  String get quantityMessageText => isQuantityValid ? "Valid" : "Quantity must be between 5 and 10";
  Color get quantityMessageColor => isQuantityValid ? Colors.green : Colors.red;

  // TODO Task 2.2 : add the selected category state
  void onCategoryChanged(GroceryCategory? newCategory) {
    if (newCategory == null) return;
    setState(() {
      itemCategory = newCategory;
    });
  }

  // TODO Task 2.3 : add a getter isFormValid
  bool get isFormValid => isValueValid && isQuantityValid;

  void onCreate() {
    if (!isFormValid) return;

    // TODO Task 2.4 :
    //  1 - Create a grocery with the name, quantity and category
    //  2 - Send it back to the GroceryScreen and close the form
    final newGrocery = Grocery(
      id: widget.grocery?.id,
      name: itemName.trim(),
      quantity: parsedQuantity!,
      category: itemCategory,
    );
    Navigator.pop<Grocery>(context, newGrocery);
  }

  void onCancel() {
    // Close the modal
    Navigator.pop(context);
  }

  void onNameChanged(String newValue) {
    setState(() {
      itemName = newValue;
    });
  }

  void onQuantityChanged(String newValue) {
    setState(() {
      quantityText = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.grocery != null ? "Edit item" : "Add a new item",
            style: TextStyle(fontSize: 20),
          ),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(label: Text("Title")),
            onChanged: onNameChanged,
          ),
          if (showMessage)
            Text(messageText, style: TextStyle(color: messageColor)),

          // TODO Task 2.1 : add the quantity TextField (digits only) + its message
          TextField(
            controller: _quantityController,
            decoration: InputDecoration(label: Text("Quantity")),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: onQuantityChanged,
          ),
          if (showQuantityMessage)
            Text(
              quantityMessageText,
              style: TextStyle(color: quantityMessageColor),
            ),

          // TODO Task 2.2 : add the category DropdownButton
          DropdownButton<GroceryCategory>(
            value: itemCategory,
            items: [
              for (final category in GroceryCategory.values)
                DropdownMenuItem<GroceryCategory>(
                  value: category,
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        color: category.color,
                      ),
                      SizedBox(width: 10),
                      Text(category.label),
                    ],
                  ),
                ),
            ],
            onChanged: onCategoryChanged,
          ),

          Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(onPressed: onCancel, child: Text("Cancel")),
              SizedBox(width: 10),
              // TODO Task 2.3 : disable this button when the form is invalid
              ElevatedButton(
                onPressed: isFormValid ? onCreate : null,
                child: Text(widget.grocery != null ? "Save" : "Create"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
