'use client'
import { useEffect, useState } from 'react'
export default function useOnline(){
  // Start as online on both server and client so the static HTML hydrates cleanly,
  // then read the real status after mount (offline first loads used to hit React #418).
  const [online,setOnline] = useState(true)
  useEffect(()=>{
    setOnline(navigator.onLine)
    const on = ()=>setOnline(true); const off=()=>setOnline(false)
    window.addEventListener('online',on); window.addEventListener('offline',off)
    return ()=>{ window.removeEventListener('online',on); window.removeEventListener('offline',off) }
  },[])
  return online
}
