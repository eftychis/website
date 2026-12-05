--------------------------------------------------------------------------------
{-# LANGUAGE OverloadedStrings #-}
import           Hakyll
-- import           Hakyll.Contrib.LaTeX
import qualified Data.ByteString.Lazy.Char8 as BL
import qualified Text.Jasmine as Js

--------------------------------------------------------------------------------
main :: IO ()
main = hakyll $ do
  match "images/*" $ do
    route   idRoute
    compile copyFileCompiler

  match "css/*.css" $ do
    route   idRoute
    compile compressCssCompiler

  match "scripts/*.js" $ do
    route   idRoute
    compile compressJsCompiler

  match (fromList ["about.md", "contact.markdown"]) $ do
    route   $ setExtension "html"
    compile $ pandocCompiler
      >>= loadAndApplyTemplate "templates/default.html" defaultContext
      >>= relativizeUrls

  match "pubs/*.md" $ do
    route $ setExtension "html"
    compile $ pandocCompiler
      >>= loadAndApplyTemplate "templates/pub.html"     postCtx
      >>= loadAndApplyTemplate "templates/default.html" postCtx
      >>= relativizeUrls

  create ["archive.html"] $ do
    route idRoute
    compile $ do
      posts <- recentFirst =<< loadAll "pages/*.markdown"
      let archiveCtx =
            listField "posts" postCtx (return posts) <>
            constField "title" "Archives"            <>
            defaultContext

      makeItem ""
        >>= loadAndApplyTemplate "templates/archive.html" archiveCtx
        >>= loadAndApplyTemplate "templates/default.html" archiveCtx
        >>= relativizeUrls

  create ["pubs.html"] $ do
    route idRoute
    compile $ do
      pubs <- recentFirst =<< loadAll "pubs/*.md"
      let archiveCtx =
            listField "pubs" postCtx (return pubs) <>
            constField "title" "Publication"       <>
            defaultContext

      makeItem ""
        >>= loadAndApplyTemplate "templates/pubs.html" archiveCtx
        >>= loadAndApplyTemplate "templates/default.html" archiveCtx
        >>= relativizeUrls

  match "index.html" $ do
    route idRoute
    compile $ do
      posts <- recentFirst =<< loadAll "posts/*.markdown"
      pubs <- recentFirst =<< loadAll "pubs/*.md"
      let pubIndexCtx =
            listField "posts" postCtx (return posts) <>
            listField "pubs" postCtx (return pubs)   <>
            constField "title" "Home"                <>
            defaultContext

      getResourceBody
        >>= applyAsTemplate pubIndexCtx
        >>= loadAndApplyTemplate "templates/default.html" pubIndexCtx
        >>= relativizeUrls

  match "templates/*" $ compile templateBodyCompiler


--------------------------------------------------------------------------
postCtx :: Context String
postCtx =
    dateField "date" "%B %e, %Y" <>
    defaultContext

compressJsCompiler :: Compiler (Item String)
compressJsCompiler = do
  let minifyJs = BL.unpack . Js.minify . BL.pack . itemBody
  s <- getResourceString
  return $ itemSetBody (minifyJs s) s
