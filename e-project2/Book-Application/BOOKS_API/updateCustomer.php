<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'db_connection.php';

if(isset($_POST['id']))
{
     $cusId=$_POST['id'];
     $name=$_POST['name'];
     $email=$_POST['email'];
     $phone=$_POST['phone'];
     $role=$_POST['role'];
     $pass=$_POST['password'];
     $gender=$_POST['Gender'];
     $address=$_POST['Address'];
     

     $gender == 'Male' ? $img = 'male.jpg' : $img = 'female.png';

    $query="UPDATE `customers` SET `Name` = '$name', `Email` = '$email', `Phone` = '$phone', `Address` = '$address', `ImageURL` = '$img', `Role` = '$role', `password` = '$$pass', `Gender` = '$gender' WHERE `customers.CustomerID` = '$BookID'";

    $cmd = mysqli_query($conn,$query);
      
    if($cmd)
    {
       
       echo json_encode(["success"=>1,"msg"=>"Customer updated."]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Customer Not updated!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>