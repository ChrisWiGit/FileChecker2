(******************************************************************************)
(*                                                                            *)
(* Author      : Uwe Schächterle (Corpsman)                                   *)
(*                                                                            *)
(* This file is part of FileChecker2                                          *)
(*                                                                            *)
(*  See the file license.md, located under:                                   *)
(*  https://github.com/PascalCorpsman/Software_Licenses/blob/main/license.md  *)
(*  for details about the license.                                            *)
(*                                                                            *)
(*               It is not allowed to change or remove this text from any     *)
(*               source file of the project.                                  *)
(*                                                                            *)
(******************************************************************************)
Unit Unit12;

{$MODE ObjFPC}{$H+}

Interface

Uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

Type

  { TForm12 }

  TForm12 = Class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Edit1: TEdit;
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    ListBox1: TListBox;
    Procedure Button1Click(Sender: TObject);
    Procedure Button2Click(Sender: TObject);
    Procedure Button4Click(Sender: TObject);
    Procedure Button5Click(Sender: TObject);
    Procedure FormCloseQuery(Sender: TObject; Var CanClose: Boolean);
    Procedure FormCreate(Sender: TObject);
  private
    findex: integer;
  public
    Procedure Init(index: integer);

  End;

Var
  Form12: TForm12;

Implementation

{$R *.lfm}

Uses LCLType, ufilechecker;

{ TForm12 }

Procedure TForm12.FormCreate(Sender: TObject);
Begin
  caption := 'Categories';
  edit1.text := '';
  Constraints.MinHeight := Height;
  Constraints.MinWidth := Width;
End;

Procedure TForm12.Button1Click(Sender: TObject);
Var
  i: Integer;
  s: String;
Begin
  s := trim(edit1.text);
  If s = '' Then exit;
  If (pos(Divider, s) <> 0) Or (pos(Separator, s) <> 0) Then Begin
    showmessage('Tab or ";" are not allowed to be used.'); // Das sind die Trennzeichen in der Datenbank
    exit;
  End;
  If Categories.IndexOf(s) <> -1 Then Begin
    ListBox1.ItemIndex := Categories.IndexOf(s);
    exit;
  End;
  Categories.Add(s);
  Categories.Sort;
  // Neu Sortiert übernehmen
  ListBox1.Items.Clear;
  For i := 0 To Categories.Count - 1 Do Begin
    ListBox1.Items.Add(Categories[i]);
  End;
  ListBox1.ItemIndex := Categories.IndexOf(s);
  edit1.text := '';
End;

(*
 * Löscht aCategory aus dem Datensatz, true wenn sie enthalten war
 *)

Function RemoveCategory(aIndex: Integer; Const aCategory: String): Boolean;
Var
  i, j: Integer;
Begin
  result := false;
  For i := high(DataBase[aIndex].Categories) Downto 0 Do Begin
    If DataBase[aIndex].Categories[i] = aCategory Then Begin
      For j := i To high(DataBase[aIndex].Categories) - 1 Do Begin
        DataBase[aIndex].Categories[j] := DataBase[aIndex].Categories[j + 1];
      End;
      SetLength(DataBase[aIndex].Categories, high(DataBase[aIndex].Categories));
      DBChanged := true;
      result := true;
    End;
  End;
End;

Procedure TForm12.Button2Click(Sender: TObject);
Var
  s: String;
  i, j, cnt: Integer;
Begin
  // Del Category
  If ListBox1.ItemIndex = -1 Then exit;
  s := ListBox1.Items[ListBox1.ItemIndex];
  cnt := 0;
  For i := 0 To high(DataBase) Do Begin
    For j := 0 To high(DataBase[i].Categories) Do Begin
      If DataBase[i].Categories[j] = s Then Begin
        inc(cnt);
        break;
      End;
    End;
  End;
  If cnt <> 0 Then Begin
    If Application.MessageBox(pchar(format('"%s" is used by %d files, delete it anyway ?', [s, cnt])), 'Question', MB_ICONQUESTION Or MB_YESNO) <> ID_YES Then exit;
    For i := 0 To high(DataBase) Do Begin
      RemoveCategory(i, s);
    End;
  End;
  Categories.Delete(ListBox1.ItemIndex);
  Init(findex);
End;

Procedure TForm12.Button4Click(Sender: TObject);
Var
  i: Integer;
Begin
  // Add Category to dataset
  If ListBox1.ItemIndex <> -1 Then Begin
    // Schon zugeordnet
    For i := 0 To high(DataBase[findex].Categories) Do Begin
      If DataBase[findex].Categories[i] = ListBox1.Items[ListBox1.ItemIndex] Then exit;
    End;
    setlength(DataBase[findex].Categories, high(DataBase[findex].Categories) + 2);
    DataBase[findex].Categories[high(DataBase[findex].Categories)] := ListBox1.Items[ListBox1.ItemIndex];
    Init(findex);
    DBChanged := true;
  End;
End;

Procedure TForm12.Button5Click(Sender: TObject);
Begin
  // Del Category from
  If ListBox1.ItemIndex <> -1 Then Begin
    If RemoveCategory(findex, ListBox1.Items[ListBox1.ItemIndex]) Then Init(findex);
  End;
End;

Procedure TForm12.FormCloseQuery(Sender: TObject; Var CanClose: Boolean);
Var
  i: Integer;
Begin
  Categories.Clear;
  For i := 0 To ListBox1.Items.Count - 1 Do Begin
    Categories.Add(ListBox1.Items[i]);
  End;
  Categories.Sort;
End;

Procedure TForm12.Init(index: integer);
Var
  i, OldIndex: Integer;
Begin
  findex := index;
  OldIndex := ListBox1.ItemIndex;
  label4.caption := DataBase[index].Filename;
  label6.caption := DataBase[index].Categories.Join(', ');
  ListBox1.Clear;
  For i := 0 To Categories.Count - 1 Do Begin
    ListBox1.Items.Add(Categories[i]);
  End;
  If OldIndex < ListBox1.Items.Count Then ListBox1.ItemIndex := OldIndex; // Auswahl für die nächste Aktion behalten
End;

End.

