-- Server.hs - Serveur HTTP minimal pour image scratch Haskell
{-# LANGUAGE OverloadedStrings #-}

module Main where

import Network.Wai
import Network.Wai.Handler.Warp
import Network.HTTP.Types (status200)
import Data.ByteString.Lazy.Char8 as L8
import System.Environment (lookupEnv)
import Data.Maybe (fromMaybe)
import Data.Time.Clock (getCurrentTime)
import Network.HostName (getHostName)
import Text.Read (readMaybe)

main :: IO ()
main = do
    portStr <- lookupEnv "PORT"
    let port = fromMaybe 8080 (portStr >>= readMaybe)
    L8.putStrLn $ L8.pack $ "Server starting on :" ++ show port ++ "..."
    run port app

app :: Application
app req respond = do
    hostname <- getHostName
    currentTime <- getCurrentTime

    case rawPathInfo req of
        "/health" ->
            respond $ responseLBS status200
                [("Content-Type", "text/plain")]
                "OK\n"

        "/info" ->
            respond $ responseLBS status200
                [("Content-Type", "application/json")]
                (L8.pack $ "{\"hostname\":\"" ++ hostname ++
                          "\",\"image\":\"scratch\",\"language\":\"haskell\"}\n")

        _ ->
            respond $ responseLBS status200
                [("Content-Type", "text/plain")]
                (L8.pack $ "Hello from " ++ hostname ++
                          " (Haskell scratch)!\nTime: " ++ show currentTime ++ "\n")
