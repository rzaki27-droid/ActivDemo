

table 50950 Container
{
    Caption = 'Container';
    LookupPageID = "Containers";
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; "Amount"; Decimal)
        {
            Caption = 'Amount';
            DecimalPlaces = 0 : 5;
        }
        field(3; "Vendor Code"; code[20])
        {
            caption = 'Vendor Code';
            TableRelation = Vendor;
        }
        field(5; "Charge Type"; Option)
        {
            Caption = 'Charge Type';
            OptionMembers = "Freight","Maintenance","Duty";
        }
        field(4; "Item Charge Assignment"; Enum ItemChargeAssignment)
        {
            caption = 'Item Charge Assignment';
        }
    }

    keys
    {
        key(Key1; "Code")
        {
            Clustered = true;
        }
    }



}