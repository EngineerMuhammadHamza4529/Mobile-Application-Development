<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_GET['Title']))
{
     $BookID=$_GET['BookID']; // ?BookID=650&Title=Testing&Price=100&StockQuantity=100&AuthorID=73&description=this is just for testing purposes&CategoryId=19
     $title=$_GET['Title'];
     $price=$_GET['Price'];
     $stockqty=$_GET['StockQuantity'];
     $authors=$_GET['AuthorID'];
     $desc=$_GET['description'];
     $cat=$_GET['CategoryId'];
     

    $query="UPDATE `books` SET `Title` = '$title', `ISBN` = NULL, `Price` = '$price', `StockQuantity` = '$stockqty', `ImageURL` = 'test.jpg', `AuthorID` = (SELECT authors.id from authors WHERE authors.author_name = '$authors'), `description` = '$desc', `CategoryId` = (SELECT category.id FROM category WHERE category.name = '$cat') WHERE `books.BookID` = '$BookID'";

    $cmd = mysqli_query($conn,$query);
      
    if($cmd)
    {
       
       echo json_encode(["success"=>1,"msg"=>"Product updated."]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Product Not updated!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>