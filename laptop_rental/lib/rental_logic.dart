
const kLaptopPerHour = 1000;
const kChargerPerLaptop = 500;
const kBagPerLaptop = 800;

//Stage 2 --> Logic to calculate price is complete!
int discountPercent(int hrs, int amountPc) {
   if (amountPc >=3){return 15;} // the best discount 
   else if(hrs>=4){return 10;} // the second discount by hrs.
   else{return 0;} // no discount involved.
}

double calculate(int hrs,int amountPc, bool bag, bool charger){
    double total = bag ? amountPc*kBagPerLaptop.toDouble() : 0.0; // bags, one per laptop.
    total+= charger ? amountPc*kChargerPerLaptop.toDouble(): 0.0; // Same for Chargers.

   int percent = discountPercent(hrs, amountPc); // 15, 10 or 0.
   total += hrs * amountPc * kLaptopPerHour * (100 - percent) / 100; // laptops after discount

   return total/100; // find the final sum in Shekels , not Agurot.

}

//Stage 3 --> Logic to find constraint is complete!.
int personalLimit(String idA,String idB){
  int digitA = (idA.isEmpty) ? 10: int.tryParse(idA[idA.length - 1]) ?? 10; //retreving the last digit or 10 if the id is empty.
  int digitB = (idB.isEmpty) ? 10: int.tryParse(idB[idB.length - 1]) ?? 10;
  if(digitB==10 && digitA == 10){return 40;}
  int minVal = (digitB == 10 || (digitA != 10 && int.parse(idA) < int.parse(idB))) ? digitA : digitB; // find the minimal digit one, but also checks if idA is smaller than idB.
  return minVal+20;
}

//Stage 4 --> Logic to find input validation is compelete!.
int? parseWhole(String buff){
    final buffTest = buff.trim(); // trim the buffer beforehand
    final regDetect = RegExp(r'^[0-9]+$'); // tester for regex
    return (!regDetect.hasMatch(buffTest)) ? null: int.tryParse(buffTest); // if the text remain the same, do tryParse , otherwise null.
}

Map<String, String> parseRequest(String name, String computersText, String hoursText, int limit){
    final errors = <String, String>{};
    if(name.trim().isEmpty){errors["name"] ='Name is required';}
    final pcNums=parseWhole(computersText);    
    if(pcNums == null ){errors["Computer"] ='Not Integer Number';}
    else if(pcNums > 5  || pcNums < 1){errors["Computer"] = "Computer Number is in range 1 to 5";}
    final hrsNums = parseWhole(hoursText);
    if (hrsNums == null) {
    errors["Hours"] = 'Not Integer Number';
    } else if (hrsNums > 8 || hrsNums < 1) {
    errors["Hours"] = "Hours Number is in range 1 to 8";
    }
    if (pcNums != null && hrsNums != null &&
    !errors.containsKey("Computer") && !errors.containsKey("Hours") &&
    pcNums * hrsNums > limit){
        errors["Limit"] ="Over the personal limit by hours";
    } 
    return errors;
    
}  

//Stage 5 --> Reading the Logic File is compelete!.

class RentalRequest { // Object of requestment to rent a computer.
  final String name;
  final int computers;
  final int hours;
  final bool charger;
  final bool bag;
  const RentalRequest(
    this.name,
    this.computers,
    this.hours,
    this.charger,
    this.bag,
  );

  // Operator for comparing two requests.
  @override
  bool operator ==(Object other) =>
      other is RentalRequest &&
      other.name == name &&
      other.computers == computers &&
      other.hours == hours &&
      other.charger == charger &&
      other.bag == bag;

  @override
  int get hashCode => Object.hash(name, computers, hours, charger, bag); // new hashing function for objects.
}

// a valid RentalRequest OR errors by field
class ParseResult {
  // TODO
  final RentalRequest? req;
  final Map<String, String> errors;
  const ParseResult(this.req,this.errors);
}

// the 4 amounts in agorot (laptops before discount, accessories, discount, total) + the request
class RentalQuote {
  final RentalRequest request;
  final int laptops, accessories, percent, discount, total;
  const RentalQuote(this.request, this.laptops, this.accessories, this.percent, this.discount, this.total);
}

// agorot -> text with 2 decimals: 14100 -> "141.00"
String money(int agorot)  =>
      '${agorot ~/ 100}.${(agorot % 100).toString().padLeft(2, '0')}';







