pageextension 50951 LocationCard extends "Location Card"
{
    layout
    {

        addafter("Use As In-Transit")
        {
            field("Amount %"; Rec."Amount %")

            {
                ToolTip = 'Amount %';
                ApplicationArea = all;
            }
        }
    }

}